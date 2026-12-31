#!/bin/sh
#===============================================================================
# iptvproxy_config.sh —— 软件中心插件「IPTV Proxy」主控脚本
#
# 调用约定（软件中心插件的通用写法）：
#   软件中心 httpdb :  iptvproxy_config.sh <请求id> <命令>
#                      命令 = web_submit | status | version | ifaces | log | mr_off
#   init.d 钩子     :  iptvproxy_config.sh <动作>   动作 = start | boot_up | start_nat | stop
#   perp 守护进程   :  同一个 perp 服务按模式直接守护 igmpproxy 或 udpxy
#
# 真正的接管逻辑在 iptvproxy-base.sh（配置生成 / 防火墙 / 反向路径过滤 / 进程守护），
# 本脚本只负责读写 dbus、拼参数、配合软件中心与 perp；两个脚本只依赖本目录下的文件。
#
# UDP 代理（udpxy）的调用方式来自固件 rc/wan.c: start_igmpproxy():
#   eval("/usr/sbin/udpxy", "-m", udpxy_if_alt ? get_wanface() : wan_ifname,
#        "-p", udpxy_enable_x, "-B", "65536",
#        "-c", udpxy_clients, "-a", lan_ifname ?: "br0");
# 即：-m 组播上游接口、-p HTTP 监听端口、-B 接收缓冲、-c 最大客户端数、-a 监听地址。
# 本插件复用 base 解析出的上游/下游接口，并额外用 -T 交给 perp 守护（前台运行），
# 用 -l 把日志写到本插件运行目录，避免和固件自带的 udpxy 混淆。
#===============================================================================

source /jffs/softcenter/scripts/base.sh
eval $(dbus export iptvproxy_)
alias echo_date='echo 【$(TZ=UTC-8 date -R +%Y年%m月%d日\ %X)】:'

MODULE=iptvproxy
BASE=/jffs/softcenter/scripts/${MODULE}-base.sh
WORKDIR=/jffs/softcenter/configs/${MODULE}
CONF=${WORKDIR}/${MODULE}.conf
# 运行态目录必须是 /tmp/iptvproxy 之外的路径！软件中心离线安装时会把压缩包解到
# /tmp/iptvproxy（顶层目录名就是插件名），装完再 rm -rf 掉那个目录；用同名目录会
# 让安装过程顺手删掉正在运行的实例的日志、防火墙原始备份(rules.added/rp_filter.saved)。
STATE_DIR=/tmp/${MODULE}-run
PERP_HOME=/jffs/softcenter/perp
PERP_DIR=${PERP_HOME}/${MODULE}
# 两种模式共用一个 perp 服务：IGMP 模式 exec igmpproxy，
# UDP 模式 exec udpxy -T，守护进程因此能兼容两种运行方式。
IGMPPROXY_BIN=/usr/sbin/igmpproxy
UDPXY_BIN=/usr/sbin/udpxy
UDPXY_LOG=${STATE_DIR}/udpxy.log
UDPXY_BUFSIZE=65536
FLOW_FILE=${STATE_DIR}/ifaces
LOG_FILE=/tmp/upload/${MODULE}_log.txt
LOCK_FILE=/var/lock/${MODULE}.lock
TERM_STR="IG01P05X"
# 插件版本号以 dbus 为准：install.sh 从打包进插件的 version 文件读取后写入
# iptvproxy_version，避免脚本里再硬编码一份、升级时忘记同步。
PLUGIN_VER=$iptvproxy_version
[ -n "${PLUGIN_VER}" ] || PLUGIN_VER="unknown"

#-------------------------------------------------------------------------------
# 通用工具
#-------------------------------------------------------------------------------
set_lock(){
    if [ -x "$(which flock 2>/dev/null)" ]; then
        exec 9>"$LOCK_FILE"
        flock -n 9 && return 0
    elif mkdir "${LOCK_FILE}.d" 2>/dev/null; then
        trap 'rmdir "${LOCK_FILE}.d" 2>/dev/null' EXIT
        return 0
    fi
    http_response "$1"
    exit 1
}

unset_lock(){
    if [ -x "$(which flock 2>/dev/null)" ]; then
        flock -u 9
        exec 9>&-
    else
        rmdir "${LOCK_FILE}.d"
        trap - EXIT
    fi
}

# dbus 里的值可能是空的（首次安装），统一补默认值
apply_defaults(){
	[ -z "${iptvproxy_enable}" ]     && iptvproxy_enable="0"
	[ -z "${iptvproxy_mode}" ]       && iptvproxy_mode="igmp"
	[ -z "${iptvproxy_watchdog}" ]   && iptvproxy_watchdog="1"
	[ -z "${iptvproxy_quickleave}" ] && iptvproxy_quickleave="1"
	[ -z "${iptvproxy_firewall}" ]   && iptvproxy_firewall="1"
	[ -z "${iptvproxy_rpfilter}" ]   && iptvproxy_rpfilter="1"
	[ -z "${iptvproxy_force}" ]      && iptvproxy_force="0"
	[ -z "${iptvproxy_upstream}" ]   && iptvproxy_upstream=""
	[ -z "${iptvproxy_downstream}" ] && iptvproxy_downstream=""
	[ -z "${iptvproxy_altnet}" ]     && iptvproxy_altnet="0.0.0.0/0"
	[ -z "${iptvproxy_udpxy_port}" ]    && iptvproxy_udpxy_port="4022"
	[ -z "${iptvproxy_udpxy_clients}" ] && iptvproxy_udpxy_clients="10"
	case "${iptvproxy_mode}" in
		igmp|udp) : ;;
		*) iptvproxy_mode="igmp" ;;
	esac
	return 0
}

mode_is_udp(){ [ "${iptvproxy_mode}" = "udp" ]; }
mode_label(){
	if mode_is_udp; then echo "UDP Proxy"; else echo "IGMP Proxy"; fi
}

# 只在用户真的填了内容时才写 dbus；留空则删除该键，
# 这样页面重新加载时输入框仍是空的（不会出现“用户没配却显示已配置”）
dbus_put(){
	_k="$1"; _v="$2"
	if [ -z "${_v}" ]; then
		dbus remove "${_k}" >/dev/null 2>&1
	else
		dbus set "${_k}"="${_v}"
	fi
}

# 网页提交上来的值会被拼进 rc.main，先做白名单清洗，避免破坏引号
sanitize_web_fields(){
	_UP=$(echo "${_RAW_UP}" | sed 's/[^A-Za-z0-9._:-]//g')
	_DN=$(echo "${_RAW_DN}" | sed 's/[^A-Za-z0-9._:-]//g')
	_AN=$(echo "${_RAW_AN}" | sed 's/[^A-Za-z0-9./ ]//g' | tr -s ' ' | sed 's/^ *//;s/ *$//')
	_UPORT=$(echo "${_RAW_UDP_PORT}" | sed 's/[^0-9]//g')
	_UCLIENTS=$(echo "${_RAW_UDP_CLIENTS}" | sed 's/[^0-9]//g')
	case "${_RAW_MODE}" in
		udp) _MODE="udp" ;;
		*)   _MODE="igmp" ;;
	esac
	dbus_put iptvproxy_mode         "${_MODE}"
	dbus_put iptvproxy_upstream      "${_UP}"
	dbus_put iptvproxy_downstream    "${_DN}"
	dbus_put iptvproxy_altnet        "${_AN}"
	dbus_put iptvproxy_udpxy_port    "${_UPORT}"
	dbus_put iptvproxy_udpxy_clients "${_UCLIENTS}"
	iptvproxy_mode=${_MODE}
	iptvproxy_upstream=${_UP}
	iptvproxy_downstream=${_DN}
	iptvproxy_altnet=${_AN}
	iptvproxy_udpxy_port=${_UPORT}
	iptvproxy_udpxy_clients=${_UCLIENTS}
	return 0
}

# 开关值(1/0) → 诊断日志里的「开 / 关」
onoff(){
	[ "$1" = "1" ] && echo "开" || echo "关"
}

# 诊断日志正文折行。
# 网页上的日志框不能横向滚动(overflow-x:hidden)，超出可见宽度的行会被直接裁掉，
# 所以长行由后端折开。中文一个字 3 字节、占 2 列，直接数字节会折歪，这里按显示宽度
# 算；断行只落在空格处，所以不会把一个汉字切成两半。
wrap_text(){
	awk -v w=84 -v ind=6 '
		# 显示宽度: 汉字/全角(3 字节)算 2 列, 其余算 1 列, UTF-8 续字节不重复计
		function wid(s,   i, n, c, wd) {
			n = length(s); wd = 0
			for (i = 1; i <= n; i++) {
				c = substr(s, i, 1)
				if (c ~ /[\200-\277]/) continue
				wd += (c ~ /[\340-\377]/) ? 2 : 1
			}
			return wd
		}
		# 折点: 宽度不超过 lim 的最后一个空格; 没有空格就退回最后一个完整字符
		function cutpos(s, lim,   i, n, c, wd, best) {
			n = length(s); wd = 0; best = 0
			for (i = 1; i <= n; i++) {
				c = substr(s, i, 1)
				if (c !~ /[\200-\277]/) wd += (c ~ /[\340-\377]/) ? 2 : 1
				if (wd > lim) break
				if (c == " ") best = i - 1
			}
			return (best > 0) ? best : i - 1
		}
		{
			sub(/[ \t]+$/, "")
			if (wid($0) <= w) { print; next }
			_pad = substr("                    ", 1, ind)
			_s = $0
			for (_i = 0; _i < 100 && wid(_s) > w; _i++) {
				_o = length(_s)
				_c = cutpos(_s, w)
				if (_c <= 0) break
				print substr(_s, 1, _c)
				_t = substr(_s, _c + 1)
				sub(/^[ \t]+/, "", _t)
				if (length(_t) >= _o) break
				_s = _pad _t
			}
			print _s
		}'
}

# 调用 iptvproxy-base.sh，逐项引用，值里带空格也不会被拆开
igmp_base(){
	_cmd="$1"; shift
	set -- "${_cmd}" \
		--workdir "$WORKDIR" \
		--conf "$CONF" \
		--state-dir "$STATE_DIR" \
		--release-mc-router
	# 只有用户显式配置了上游才传 --upstream；留空交给 iptvproxy-base.sh 自动探测，
	# 这样多服务 WAN / IPTV 口 / PPPoE 的优先级只在 base 里维护一份。
	[ -n "${iptvproxy_upstream}" ]    && set -- "$@" --upstream "${iptvproxy_upstream}"
	[ -n "${iptvproxy_downstream}" ] && set -- "$@" --downstream "${iptvproxy_downstream}"
	[ -n "${iptvproxy_altnet}" ]     && set -- "$@" --altnet "${iptvproxy_altnet}"
	[ "${iptvproxy_quickleave}" = "0" ] && set -- "$@" --no-quickleave
	[ "${iptvproxy_firewall}" = "0" ]   && set -- "$@" --no-firewall
	[ "${iptvproxy_rpfilter}" = "0" ]   && set -- "$@" --no-rp-filter
	[ "${iptvproxy_force}" = "1" ]      && set -- "$@" --force
	if [ "$_cmd" = run ]; then exec sh "$BASE" "$@"; fi
	sh "$BASE" "$@"
}

# 让 perp 守护前台进程。接口、端口和配置作为参数传递。
make_perp(){
    mkdir -p "$PERP_DIR" || return 1
    cat > "$PERP_DIR/rc.main" <<'RC_MAIN'
#!/bin/sh
[ "$1" = start ] || exit 0
exec /jffs/softcenter/scripts/iptvproxy_config.sh supervise
RC_MAIN
    chmod +x "$PERP_DIR/rc.main" && chmod +t "$PERP_DIR"
}

supervise(){
    [ "$iptvproxy_enable" = 1 ] || return 1
    mkdir -p "$STATE_DIR" || return 1
    igmp_base rules >>"$STATE_DIR/$MODULE.log" 2>&1
    if mode_is_udp; then
        udpxy_check_settings || return 1
        IFS='|' read -r up down < "$FLOW_FILE" || return 1
        [ -n "$up" ] && [ -n "$down" ] || return 1
        exec "$UDPXY_BIN" -T -m "$up" -p "$iptvproxy_udpxy_port" -B "$UDPXY_BUFSIZE" -c "$iptvproxy_udpxy_clients" -a "$down" -l "$UDPXY_LOG"
    fi
    igmp_base run
}

#-------------------------------------------------------------------------------
# 弹窗里的输出：只留「好看的那几行」
#
# 网页上的「开启/关闭」是以日志弹窗的形式回报的，用户要看的是结果和结果里最要紧
# 的一两句；接管脚本(iptvproxy-base.sh)的输出是给命令行/排查用的，逐行铺开会把
# 弹窗淹掉。所以这里统一成：
#   * 成功 → 不打印，细节留给「诊断日志」按钮
#   * 失败 → 缩进打出来，这种时候细节正是用户要的
#   * [WARN] 只统计条数，末尾给一句「点诊断日志查看详情」
#-------------------------------------------------------------------------------
_WARNS=0
base_run(){
	_OUT=$(igmp_base "$@" 2>&1)
	_rc=$?
	_w=$(printf '%s\n' "${_OUT}" | grep -c '^\[WARN\] [^ ]')
	_WARNS=$((_WARNS + _w))
	[ ${_rc} -ne 0 ] && printf '%s\n' "${_OUT}" | sed 's/^/      /'
	return ${_rc}
}
base_warn_sum(){
	if [ "${_WARNS}" -gt 0 ]; then
		echo_date "⚠️ 有 ${_WARNS} 处提醒，点「诊断日志」查看详情"
	fi
	return 0
}
# 弹窗里补一行接口流向：优先读启动时记录的运行态文件；
# 老版本没有该文件时再退回解析 igmpproxy 配置。
show_iface_flow(){
	_u=""; _d=""
	if [ -f "${FLOW_FILE}" ]; then
		_u=$(cut -d'|' -f1 "${FLOW_FILE}" 2>/dev/null)
		_d=$(cut -d'|' -f2 "${FLOW_FILE}" 2>/dev/null)
	fi
	[ -n "${_u}" ] || _u=$(awk '/^phyint .* upstream/{print $2}' ${CONF} 2>/dev/null)
	[ -n "${_d}" ] || _d=$(awk '/^phyint .* downstream/{print $2}' ${CONF} 2>/dev/null)
	if [ -n "${_u}" ] && [ -n "${_d}" ]; then
		echo "    上游 → 下游: ${_u} → ${_d}"
	fi
	return 0
}

# 检查当前模式对应的进程是否真的起来了
detect_running_status(){
	_i=0
	while :; do
		if mode_is_udp; then
			_pid=$(list_ours_udpxy | awk 'NR==1{print}')
		else
			_pid=$(pidof igmpproxy | awk '{print $1}')
		fi
		[ -n "${_pid}" ] && break
		_i=$((${_i}+1))
		[ ${_i} -ge 8 ] && break
		sleep 1
	done
	if [ -n "${_pid}" ]; then
		echo_date "✅ $(mode_label) 启动成功！PID：${_pid}"
		return 0
	fi
	echo_date "❌ $(mode_label) 启动失败，请点「诊断日志」查看原因！"
	return 1
}

#-------------------------------------------------------------------------------
# 页面下拉框用的可选接口列表，返回 "上游候选|下游候选"（空格分隔）
#
#   这里列的是「有可能」承担该角色的**接口类型**——不判断它现在有没有 IPv4
#   地址、也不判断它上面有没有 IPTV 组播（这些只能用户实测，选错不会弄坏配置，
#   最多是不通）。所以候选给得宽一点，用户不用手打接口名。
#     上游候选（WAN / IPTV 侧）：ppp*/pppoe*、eth*、vlan*、wwan*/rmnet*/mbim*、
#                                usb*/cdc*/ncm*、apcli*（无线 STA）、隧道/VPN
#     下游候选（LAN / 内网侧）：br*、lan*、eth*、vlan*、ra*/rax*（无线 AP）
#   再补上 nvram 里登记过的 IPTV / WAN 接口名（拨号还没建立时也允许选）。
#-------------------------------------------------------------------------------

# 接口当前的 IPv4 地址；取不到就是空（说明这个口还没起来 / 没有地址）。
# 先试 iproute2，再兼容 BusyBox 的 "inet addr:" 和老式 "inet " 两种 ifconfig 输出。
iface_addr(){
	_a=$(ip -4 addr show dev "$1" 2>/dev/null | awk '/^[[:space:]]*inet /{sub("/.*", "", $2); print $2; exit}')
	[ -n "${_a}" ] || _a=$(ifconfig "$1" 2>/dev/null | sed -n 's/.*inet addr:\([0-9][0-9.]*\).*/\1/p' | head -n 1)
	[ -n "${_a}" ] || _a=$(ifconfig "$1" 2>/dev/null | awk '$1=="inet"{sub("addr:", "", $2); sub("/.*", "", $2); print $2; exit}')
	printf '%s' "${_a}"
}

# 上游留空时由 base 统一自动探测：
#   固件 IPTV/多服务 WAN 接口（iptv_ifname / br101）→ 可用 PPPoE → wan0_ifname
#   → wan_ifname → 默认路由（均优先取有 IPv4 的）。
# 这里只负责把 base 的结果拿给页面/诊断显示，不再自己维护一套优先级，
# 免得像多服务 WAN 那样页面显示与真正启动用的接口不一致。
preferred_upstream(){
	[ -f "${BASE}" ] || return 0
	sh "${BASE}" auto --workdir "$WORKDIR" --conf "$CONF" --state-dir "$STATE_DIR" 2>/dev/null | head -n 1
}

# 最终上游接口：用户显式配置的最优先；没配置才用 base 自动探测的结果
upstream_final(){
	if [ -n "${iptvproxy_upstream}" ]; then
		echo "${iptvproxy_upstream}"
	else
		preferred_upstream
	fi
}

iface_candidates(){
	_lan=$(nvram get lan_ifname)
	[ -z "${_lan}" ] && _lan="br0"

	_up=""
	_down=""

	for _i in $(ls /sys/class/net 2>/dev/null); do
		case "${_i}" in
			# 恒排除：环回口与内核中间层虚拟设备，不可能做 IGMP 上下游
			lo|bonding_masters|imq*|ifb*|dummy*|teql*|gre*|gretap*|erspan*|sit*|ip_vti*|ip6_*|ip6tnl*|ip6gre*|docker*|veth*|br-*|kube*)
				continue
				;;
		esac
		_addr=$(iface_addr "${_i}")
		# 下游候选：面向内网的口，只列已经有 IPv4 地址的（一般就是 br0）。
		# 挂在 br0 里的 lan1/ra0 交换口没有自己的地址，列出来只会让人选错。
		case "${_i}" in
			br*|lan*|eth*|vlan*|ra*|rax*|rai*|wl*|wlan*)
				[ -n "${_addr}" ] && _down="${_down} ${_i}"
				;;
		esac
		# 上游候选：WAN 侧（PPPoE / WAN 以太口 / VLAN / 无线 STA / 蜂窝 / USB 网卡 / 隧道），
		# 同样只列有 IPv4 的；ppp/pppoe 例外——还没拨上号时也该能选，等它拨上来即可。
		case "${_i}" in
			ppp*|pppoe*)
				_up="${_up} ${_i}"
				;;
			eth*|vlan*|wwan*|ww*|rmnet*|mbim*|qmi*|cdc*|ncm*|usb*|mii*|apcli*|cl*|tailscale*|tun*|tap*|wg*|vpn*)
				[ -n "${_addr}" ] && _up="${_up} ${_i}"
				;;
		esac
	done

	# 排序：越可能用到的口越靠前（上游：可用的 ppp → 其它 ppp → eth → vlan，
	# 下游 lan_ifname→br→lan→eth），并去重
	_up=$(echo ${_up} | tr ' ' '\n' | while read -r _n; do
		[ -z "${_n}" ] && continue
		_addr=$(iface_addr "${_n}")
		case "${_n}" in
			# 越可能用到的口越靠前：拨上号的 ppp → 其它 ppp（还没拨号）→ 以太口/VLAN → 其余
			ppp*|pppoe*) [ -n "${_addr}" ] && _r=1 || _r=4 ;;
			eth*|vlan*)  _r=2 ;;
			*)           _r=3 ;;
		esac
		echo "${_r} ${_n}"
	done | sort -k1,1n -k2,2 | awk '!seen[$2]++ {printf "%s ", $2}')

	_down=$(echo "${_lan} ${_down}" | tr ' ' '\n' | while read -r _n; do
		[ -z "${_n}" ] && continue
		case "${_n}" in
			${_lan}) _r=1 ;;
			br*)     _r=2 ;;
			lan*)    _r=3 ;;
			eth*)    _r=4 ;;
			*)       _r=9 ;;
		esac
		echo "${_r} ${_n}"
	done | sort -k1,1n -k2,2 | awk '!seen[$2]++ {printf "%s ", $2}')

	# 第 3 段是「上游留空时实际会用哪个口」，页面用它给「自动探测」加上注解
	echo "${_up}|${_down}|$(preferred_upstream)"
}

# 上游候选里「已经有 IPv4 地址」的那些口(空格分隔):
# 只有它们能被 igmpproxy 建成上游 Vif。用来在用户选错口时把真正能用的口列给他。
upstream_with_addr(){
	for _n in $(iface_candidates | cut -d'|' -f1); do
		[ -n "$(iface_addr ${_n})" ] && printf '%s ' "${_n}"
	done
	return 0
}

#-------------------------------------------------------------------------------
# igmpproxy 进程清点 / 清理
# 为什么不能只用 pidof：本固件的 pidof 是 cmdline 子串匹配，会把本脚本自己、
# 甚至 ps|grep 管道里的字都算成 igmpproxy。这里按 argv[0] 的基名判断。
#-------------------------------------------------------------------------------
igmp_argv0(){
	_c=$(cat "/proc/$1/cmdline" 2>/dev/null | tr '\0' ' ')
	_a0=${_c%% *}
	[ -n "${_a0}" ] && echo "${_a0##*/}"
}

list_igmp_pids(){
	for _d in /proc/[0-9]*; do
		_p=${_d#/proc/}
		[ "${_p}" = "$$" ] && continue
		[ "$(igmp_argv0 ${_p})" = "igmpproxy" ] && echo ${_p}
	done
}

# 只列出「本插件拉起的」：命令行里带着本插件的配置或状态目录
list_ours_igmp(){
	for _p in $(list_igmp_pids); do
		_c=$(cat "/proc/${_p}/cmdline" 2>/dev/null | tr '\0' ' ')
		case "${_c}" in
			*"${CONF}"*|*"${STATE_DIR}"*) echo ${_p} ;;
		esac
	done
}

# 结束指定 pid 并等到进程真的消失。IGMP 是独占的 raw socket(端口 4022)，
# 上一个实例没退干净就拉新的，新实例会立刻以 98(Address already in use) 退出。
kill_igmp_pids(){
	[ -n "$1" ] || return 0
	for _p in $1; do kill ${_p} 2>/dev/null; done
	_i=0
	while [ ${_i} -lt 10 ]; do
		_left=""
		for _p in $1; do
			[ -d "/proc/${_p}" ] && _left="${_left} ${_p}"
		done
		[ -z "${_left}" ] && { sleep 1; return 0; }
		_i=$((_i+1))
		sleep 1
	done
	echo_date "   ⚠️ 仍有进程不响应 TERM，用 KILL 结束：${_left}"
	for _p in ${_left}; do kill -9 ${_p} 2>/dev/null; done
	sleep 1
	return 0
}

# 固件自带的组播转发进程（Broadcom 机型是 /bin/mcpd）。它和 igmpproxy 都要求
# 独占 IGMP raw socket，先停掉它并等进程退出，再让引擎启动。
mc_holder_pids(){
	for _d in /proc/[0-9]*; do
		_p=${_d#/proc/}
		[ "${_p}" = "$$" ] && continue
		[ "$(igmp_argv0 ${_p})" = "mcpd" ] && echo ${_p}
	done
}

release_mc_holder(){
	_p=$(mc_holder_pids)
	[ -n "${_p}" ] || return 0
	echo_date "🟠 固件自带的组播进程 mcpd(PID $(echo ${_p} | tr '\n' ' ')) 占着 IGMP，先停掉它..."
	kill_igmp_pids "${_p}"
	return 0
}

#-------------------------------------------------------------------------------
# UDP 代理（udpxy）进程清点 / 启停
#
# 固件 rc/wan.c 是直接用 eval 拉 daemon：
#   /usr/sbin/udpxy -m <上游> -p <端口> -B 65536 -c <客户端数> -a <监听地址>
# 这里沿用同样的参数，但：
#   * 进程守护开启时加 -T 交给独立 perp 服务（foreground，perd 才能看住）；
#   * 总是加 -l <本插件运行目录>/udpxy.log，用这个唯一路径识别“本插件拉起的
#     udpxy”，绝不误杀固件自己或别的插件拉起的实例。
#-------------------------------------------------------------------------------
list_udpxy_pids(){
	for _d in /proc/[0-9]*; do
		_p=${_d#/proc/}
		[ "${_p}" = "$$" ] && continue
		[ "$(igmp_argv0 ${_p})" = "udpxy" ] && echo ${_p}
	done
}

# 只列出命令行里带本插件 udpxy 日志路径的实例
list_ours_udpxy(){
	for _p in $(list_udpxy_pids); do
		_c=$(cat "/proc/${_p}/cmdline" 2>/dev/null | tr '\0' ' ')
		case "${_c}" in
			*"${UDPXY_LOG}"*) echo ${_p} ;;
		esac
	done
}

# 复用 kill_igmp_pids 的“发 TERM 后等进程真正退出，再 KILL”逻辑
kill_udpxy_pids(){
	[ -n "$1" ] || return 0
	for _p in $1; do kill ${_p} 2>/dev/null; done
	_i=0
	while [ ${_i} -lt 10 ]; do
		_left=""
		for _p in $1; do
			[ -d "/proc/${_p}" ] && _left="${_left} ${_p}"
		done
		[ -z "${_left}" ] && { sleep 1; return 0; }
		_i=$((_i+1))
		sleep 1
	done
	for _p in ${_left}; do kill -9 ${_p} 2>/dev/null; done
	sleep 1
	return 0
}

# udpxy 的上游：优先用 igmpproxy 刚刚实际生成到配置里的接口，
# 这样“自动探测”和用户手动选择都与 IPTV 代理完全一致。
udpxy_upstream_iface(){
	_u=$(awk '/^phyint /{for(i=2;i<=NF;i++) if($i=="upstream"){print $2; exit}}' "${CONF}" 2>/dev/null)
	[ -n "${_u}" ] || _u=$(upstream_final)
	[ -n "${_u}" ] || _u=$(nvram get iptv_ifname 2>/dev/null)
	[ -n "${_u}" ] || _u=$(nvram get wan0_ifname 2>/dev/null)
	[ -n "${_u}" ] || _u=$(nvram get wan_ifname 2>/dev/null)
	printf '%s' "${_u}"
}

# udpxy 的 -a（HTTP 监听地址）：与固件一致，默认用 nvram 的 lan_ifname/br0
udpxy_downstream_iface(){
	_d="${iptvproxy_downstream}"
	[ -n "${_d}" ] || _d=$(nvram get lan_ifname 2>/dev/null)
	[ -n "${_d}" ] || _d="br0"
	printf '%s' "${_d}"
}

# 参数校验：端口沿用固件页面的 1024-65535；客户端数沿用 udpxy 源码的 1-5000
udpxy_check_settings(){
	case "${iptvproxy_udpxy_port}" in
		''|*[!0-9]*) echo_date "❌ UDP 代理端口必须是数字（1024-65535）"; return 1 ;;
	esac
	if [ "${iptvproxy_udpxy_port}" -lt 1024 ] || [ "${iptvproxy_udpxy_port}" -gt 65535 ]; then
		echo_date "❌ UDP 代理端口 ${iptvproxy_udpxy_port} 超出范围（1024-65535）"
		return 1
	fi
	case "${iptvproxy_udpxy_clients}" in
		''|*[!0-9]*) echo_date "❌ UDP 代理最大客户端数必须是数字（1-5000）"; return 1 ;;
	esac
	if [ "${iptvproxy_udpxy_clients}" -lt 1 ] || [ "${iptvproxy_udpxy_clients}" -gt 5000 ]; then
		echo_date "❌ UDP 代理最大客户端数 ${iptvproxy_udpxy_clients} 超出范围（1-5000）"
		return 1
	fi
	return 0
}

# 当前模式对应的“本插件进程”列表
active_pids(){
	if mode_is_udp; then
		list_ours_udpxy
	else
		list_ours_igmp
	fi
}

# 把实际选中的接口写到运行态文件，状态栏和诊断日志都从这里读，
# 不用区分当前模式有没有生成 igmpproxy.conf。
write_flow_file(){
	mkdir -p "${STATE_DIR}" 2>/dev/null
	printf '%s|%s\n' "$1" "$2" > "${FLOW_FILE}"
}
read_flow(){
	[ -f "${FLOW_FILE}" ] || return 1
	cat "${FLOW_FILE}"
}

# 停止本插件拉起的 udpxy
stop_udpxy(){
	_p=$(list_ours_udpxy)
	[ -n "${_p}" ] && kill_udpxy_pids "${_p}"
	return 0
}

# 非守护模式启动 udpxy：与固件 rc 一样让它自己 daemonize。
# 守护模式由 perp 的 rc.main 以 -T 前台 exec，见 make_perp()。
start_udpxy_daemon(){
	_UDP_UP="${_ACT_UP}"
	_UDP_DOWN="${_ACT_DOWN}"
	_UDP_PORT="${iptvproxy_udpxy_port}"
	_UDP_CLIENTS="${iptvproxy_udpxy_clients}"
	udpxy_check_settings || return 1

	_old=$(list_ours_udpxy)
	[ -n "${_old}" ] && kill_udpxy_pids "${_old}"
	mkdir -p "${STATE_DIR}" 2>/dev/null

	_lan_ip=$(nvram get lan_ipaddr 2>/dev/null)
	[ -n "${_lan_ip}" ] || _lan_ip=$(iface_addr "${_UDP_DOWN}")
	echo_date "🚀 以单次方式启动 UDP 代理：${_UDP_UP} → ${_UDP_DOWN}:${_UDP_PORT}（最大 ${_UDP_CLIENTS} 客户端）"
	"${UDPXY_BIN}" -m "${_UDP_UP}" -p "${_UDP_PORT}" -B "${UDPXY_BUFSIZE}" \
		-c "${_UDP_CLIENTS}" -a "${_UDP_DOWN}" -l "${UDPXY_LOG}" >/dev/null 2>&1
	_rc=$?
	[ ${_rc} -eq 0 ] || echo_date "⚠️ udpxy 启动命令返回 ${_rc}"

	_pid=""
	_i=0
	while [ ${_i} -lt 8 ] && [ -z "${_pid}" ]; do
		_pid=$(list_ours_udpxy | awk 'NR==1{print}')
		[ -n "${_pid}" ] && break
		_i=$((_i+1))
		sleep 1
	done
	if [ -n "${_pid}" ]; then
		echo_date "✅ UDP Proxy 启动成功！PID：${_pid}"
		if [ -n "${_lan_ip}" ]; then
			echo_date "   播放地址示例：http://${_lan_ip}:${_UDP_PORT}/udp/239.1.1.1:1234/"
		fi
		return 0
	fi
	echo_date "❌ UDP Proxy 启动失败（端口 ${_UDP_PORT}）；请点「诊断日志」查看 udpxy 日志。"
	[ -f "${UDPXY_LOG}" ] && tail -n 12 "${UDPXY_LOG}" | sed 's/^/      /'
	return 1
}

# 当前模式的状态短文本
active_status_text(){
	if [ "${iptvproxy_enable}" != "1" ]; then
		echo "未启用"
		return 0
	fi
	if mode_is_udp; then
		[ -x "${UDPXY_BIN}" ] || { echo "固件无 udpxy"; return 0; }
		_p=$(list_ours_udpxy | awk 'NR==1{print}')
		if [ -n "${_p}" ]; then
			echo "✅ UDP Proxy 运行中（端口 ${iptvproxy_udpxy_port}，PID ${_p}）"
		else
			echo "❌ UDP Proxy 未运行（可点「诊断日志」查看原因）"
		fi
	else
		[ -x "${IGMPPROXY_BIN}" ] || { echo "固件无 igmpproxy"; return 0; }
		_p=$(list_ours_igmp | awk 'NR==1{print}')
		if [ -n "${_p}" ]; then
			echo "✅ IGMP Proxy 运行中（PID ${_p}）"
		else
			echo "❌ IGMP Proxy 未运行（可点「诊断日志」查看原因）"
		fi
	fi
	return 0
}

# perp 里有没有本插件这个服务。
# perpls 认 PERP_BASE（base.sh 会 export，这里为保险显式再指一次），
# 输出形如 "[+ +++ ---]  igmpproxy  uptime: 487s/-s  pids: 16941/-"。
perp_service_up(){
	_ls=""
	for _d in /jffs/softcenter/bin /usr/bin /usr/sbin /bin /sbin; do
		[ -x "${_d}/perpls" ] && { _ls="${_d}/perpls"; break; }
	done
	if [ -n "${_ls}" ]; then
		PERP_BASE="${PERP_HOME}" "${_ls}" 2>/dev/null | grep -q "[[:space:]]${MODULE}[[:space:]]"
		return $?
	fi
	# 没有 perpls 时的兜底：服务目录里有 rc.main 就算在守护
	[ -f "${PERP_DIR}/rc.main" ]
	return $?
}

start_service(){
	apply_defaults
	echo_date "▶️ 启动 IPTV Proxy（$(mode_label)）..."

	if [ ! -f "${BASE}" ]; then
		echo_date "❌ 缺少 ${BASE}，插件文件不完整，请卸载后重新安装！"
		return 1
	fi

	# 先撤掉旧守护和两种模式的残留进程，保证切换模式时不会一边跑 igmpproxy、一边跑 udpxy。
	perpctl -b ${PERP_HOME} d ${MODULE} >/dev/null 2>&1
	perpctl -b ${PERP_HOME} d ${MODULE}_udpxy >/dev/null 2>&1
	rm -rf "${PERP_DIR}" "${PERP_HOME}/${MODULE}_udpxy"
	stop_udpxy
	_left=$(list_ours_igmp)
	if [ -n "${_left}" ]; then
		echo_date "🟠 清理残留的 igmpproxy：$(echo ${_left} | tr '\n' ' ')"
		kill_igmp_pids "${_left}"
	fi

	if mode_is_udp; then
		if [ ! -x "${UDPXY_BIN}" ]; then
			echo_date "❌ 本机固件里没有 ${UDPXY_BIN}，无法运行 UDP Proxy！"
			return 1
		fi
		_fw_udp=$(nvram get udpxy_enable_x)
		if [ -n "${_fw_udp}" ] && [ "${_fw_udp}" != "0" ]; then
			echo_date "❌ 固件自带的 UDP 代理仍开着 (udpxy_enable_x=${_fw_udp})，端口会冲突！"
			echo_date "   请到 高级设置 → 局域网 → IPTV，把「UDP 代理端口」设为 0 后再试。"
			return 1
		fi
	else
		if [ ! -x "${IGMPPROXY_BIN}" ]; then
			echo_date "❌ 本机固件里没有 ${IGMPPROXY_BIN}，无法运行 IGMP Proxy！"
			return 1
		fi
		# 路由器自身的组播路由会拉起固件版 igmpproxy，和本插件抢 IGMP raw socket
		_MR=$(nvram get mr_enable_x)
		if [ -n "${_MR}" ] && [ "${_MR}" != "0" ]; then
			echo_date "❌ 路由器自身的组播路由仍处于开启状态 (mr_enable_x=${_MR})，无法使用 IGMP 模式！"
			echo_date "   请先点页面上的「关闭路由器自身组播路由」按钮，"
			echo_date "   或者到 高级设置 → 局域网 → IPTV 关闭「启动组播路由」。"
			return 2
		fi
	fi

	# 显式指定的接口必须先真的存在
	_chk=""
	[ -n "${iptvproxy_upstream}" ] && [ ! -e "/sys/class/net/${iptvproxy_upstream}" ] && _chk="${_chk} 上游=${iptvproxy_upstream}"
	[ -n "${iptvproxy_downstream}" ] && [ ! -e "/sys/class/net/${iptvproxy_downstream}" ] && _chk="${_chk} 下游=${iptvproxy_downstream}"
	if [ -n "${_chk}" ]; then
		echo_date "❌ 接口不存在：${_chk}"
		echo_date "   请到「IPTV Proxy - 设置」重新选择；留空则由插件自动探测。"
		echo_date "   当前可用接口：$(iface_candidates | cut -d'|' -f1)"
		return 1
	fi

	# 显式指定的上游口应该有 IPv4 地址；PPPoE 没拨上号时只提示，交给守护重试。
	if [ -n "${iptvproxy_upstream}" ] && [ -z "$(iface_addr ${iptvproxy_upstream})" ]; then
		_alt=$(upstream_with_addr)
		case "${iptvproxy_upstream}" in
			ppp*|pppoe*)
				echo_date "⚠️ 上游接口 ${iptvproxy_upstream} 现在还没有 IPv4 地址，拨上号后守护会自动重拉。"
				;;
			*)
				if [ -n "${_alt}" ]; then
					echo_date "❌ 上游接口 ${iptvproxy_upstream} 没有 IPv4 地址，不能做组播上游。"
					echo_date "   本机有地址、能当上游的口：${_alt}"
					return 1
				fi
				echo_date "⚠️ 上游接口 ${iptvproxy_upstream} 目前没有 IPv4 地址，启动可能失败。"
				;;
			esac
	fi

	# IGMP 模式独有的占用检查；UDP 模式不占用 IGMP raw socket，不需要动 mcpd。
	if ! mode_is_udp; then
		release_mc_holder
		_other=$(list_igmp_pids)
		if [ -n "${_other}" ]; then
			echo_date "⚠️ 还有其它来源的 igmpproxy 在运行（PID $(echo ${_other} | tr ' ' ',')），"
			echo_date "   它会占用 IGMP(raw socket)；若本插件因此启动失败，可勾选「强制接管」。"
		fi
	fi

	# 两种模式都先由 base 解析接口并生成配置：IGMP 模式直接使用，
	# UDP 模式只借它得到实际的上游/下游接口，再据此拼 udpxy 参数。
	_WARNS=0
	base_run conf
	_rc=$?
	if [ ${_rc} -ne 0 ]; then
		echo_date "❌ 解析接口/生成配置失败（返回码 ${_rc}），原因见上"
		return ${_rc}
	fi
	_ACT_UP=$(awk '/^phyint .* upstream/{print $2}' "${CONF}" 2>/dev/null)
	_ACT_DOWN=$(awk '/^phyint .* downstream/{print $2}' "${CONF}" 2>/dev/null)
	if [ -z "${_ACT_UP}" ] || [ -z "${_ACT_DOWN}" ]; then
		echo_date "❌ 无法确定实际上游/下游接口（${_ACT_UP:-空} / ${_ACT_DOWN:-空}）"
		return 1
	fi
	write_flow_file "${_ACT_UP}" "${_ACT_DOWN}"
	_UDP_UP="${_ACT_UP}"
	_UDP_DOWN="${_ACT_DOWN}"
	_UDP_PORT="${iptvproxy_udpxy_port}"
	_UDP_CLIENTS="${iptvproxy_udpxy_clients}"

	# UDP 模式要求 udpxy 能解析出接口 IPv4 地址；这里提前拦住而不是等进程反复重拉。
	if mode_is_udp; then
		if [ -z "$(iface_addr "${_ACT_UP}")" ]; then
			echo_date "❌ UDP Proxy 上游接口 ${_ACT_UP} 当前没有 IPv4 地址，udpxy 无法订阅。"
			return 1
		fi
		if [ -z "$(iface_addr "${_ACT_DOWN}")" ]; then
			echo_date "❌ UDP Proxy 监听接口 ${_ACT_DOWN} 当前没有 IPv4 地址，udpxy 无法监听。"
			return 1
		fi
		udpxy_check_settings || return 1
	fi

	# 防火墙/rp_filter 对两种模式都需要（UDP 单播同样要先收到上游组播）。
	base_run rules

	if [ "${iptvproxy_watchdog}" = "1" ]; then
		echo_date "🟠 配置进程守护：$(mode_label)（perp 直接守护实际服务进程）..."
		make_perp || return 1
		perpctl -b ${PERP_HOME} A ${MODULE} >/dev/null 2>&1
		perpctl -b ${PERP_HOME} u ${MODULE} >/dev/null 2>&1
		show_iface_flow
		detect_running_status
		_rc=$?
		base_warn_sum
		return ${_rc}
	fi

	if mode_is_udp; then
		start_udpxy_daemon
		_rc=$?
		show_iface_flow
		base_warn_sum
		return ${_rc}
	fi

	echo_date "🟠 以单次方式启动 IGMP Proxy..."
	base_run up
	_rc=$?

	# 历史上出现过接管脚本对进程识别不一致的情况；只要 igmpproxy 确实在跑就按成功处理。
	if [ ${_rc} -eq 4 ] && [ -n "$(pidof igmpproxy)" ]; then
		echo_date "ℹ️ 接管脚本报告启动失败，但检测到 igmpproxy 已在运行，按成功处理。"
		_rc=0
	fi

	# 启动失败且已有 igmpproxy 占用 IGMP 时，清掉后再试一次。
	if [ ${_rc} -eq 4 ]; then
		_all=$(list_igmp_pids)
		if [ -n "${_all}" ]; then
			echo_date "🟠 检测到仍有 igmpproxy 占用 IGMP，结束它们后重试一次..."
			kill_igmp_pids "${_all}"
			base_run up
			_rc=$?
		fi
	fi
	show_iface_flow
	detect_running_status
	_igmp_rc=$?
	[ ${_igmp_rc} -ne 0 ] && _rc=${_igmp_rc}
	base_warn_sum
	if [ ${_rc} -ne 0 ]; then
		case ${_rc} in
		2) echo_date "❌ 路由器自身的组播路由没关，原因见上" ;;
		3) echo_date "❌ 已有其它来源的 igmpproxy 在跑，可勾选「强制接管」后重试" ;;
		4) echo_date "❌ igmpproxy 启动失败，原因见上" ;;
		*) echo_date "❌ iptvproxy-base.sh 返回码 ${_rc}" ;;
		esac
	fi
	return ${_rc}
}

stop_service(){
	apply_defaults
	echo_date "🛑 停止 IPTV Proxy（$(mode_label)）并回收防火墙规则..."
	perpctl -b ${PERP_HOME} d ${MODULE} >/dev/null 2>&1
	perpctl -b ${PERP_HOME} d ${MODULE}_udpxy >/dev/null 2>&1
	rm -rf "${PERP_DIR}" "${PERP_HOME}/${MODULE}_udpxy"
	stop_udpxy
	# 同时清理另一种模式可能留下的本插件进程，避免切换模式后残留。
	_igmp_left=$(list_ours_igmp)
	[ -n "${_igmp_left}" ] && kill_igmp_pids "${_igmp_left}"
	_WARNS=0
	base_run down
	rm -rf "${STATE_DIR}"
	_igmp_left=$(list_ours_igmp)
	_udp_left=$(list_ours_udpxy)
	if [ -z "${_igmp_left}" ] && [ -z "${_udp_left}" ]; then
		echo_date "✅ IPTV Proxy 已停止，防火墙规则已回收"
	else
		[ -n "${_igmp_left}" ] && echo_date "⚠️ 仍有 igmpproxy 进程存活：$(echo ${_igmp_left} | tr '\n' ' ')"
		[ -n "${_udp_left}" ] && echo_date "⚠️ 仍有本插件的 udpxy 进程存活：$(echo ${_udp_left} | tr '\n' ' ')"
	fi
	base_warn_sum
	return 0
}

#===============================================================================
# 主流程
#===============================================================================

# 网页提交上来的原始值先留底。apply_defaults 会给空值补上默认值，但“用户留空”
# 必须保持留空——否则默认值会被写进 dbus，页面下次加载就显示成“已配置”，
# 正是要避免的现象。
_RAW_MODE="${iptvproxy_mode}"
_RAW_UP="${iptvproxy_upstream}"
_RAW_DN="${iptvproxy_downstream}"
_RAW_AN="${iptvproxy_altnet}"
_RAW_UDP_PORT="${iptvproxy_udpxy_port}"
_RAW_UDP_CLIENTS="${iptvproxy_udpxy_clients}"

apply_defaults

case "$1" in
supervise) supervise ;;

#------------------------------- init.d 钩子 ----------------------------------
start)
	if [ "${iptvproxy_enable}" = "1" ]; then
		logger "[软件中心-开机自启]: IPTV Proxy 自启动开启！"
		echo_date "[软件中心-开机自启]: IPTV Proxy 自启动开启！"
		start_service
	else
		logger "[软件中心-开机自启]: IPTV Proxy 未开启，不自动启动！"
	fi
	;;

boot_up)
	if [ "${iptvproxy_enable}" = "1" ]; then
		start_service
	fi
	;;

start_nat)
	# NAT / 防火墙重启之后把组播放行规则补回来（此时不碰配置文件与进程）
	if [ "${iptvproxy_enable}" = "1" ]; then
		logger "[软件中心]-[${0##*/}]: NAT 重启，补回 IPTV 组播防火墙规则！"
		echo_date "🔁 NAT 重启，补回 IPTV 组播防火墙规则..."
		igmp_base rules 2>&1 | sed 's/^/    /'
	fi
	;;

stop)
	stop_service
	;;

#------------------------------- 软件中心接口 --------------------------------
*)
	case "$2" in

	web_submit)
		set_lock "$1"
		: > ${LOG_FILE}
		http_response "$1"
		sanitize_web_fields
		apply_defaults
		case "${iptvproxy_enable}" in
		1)
			echo_date "▶️ 开启 IPTV Proxy（$(mode_label)）" >> ${LOG_FILE}
			start_service >> ${LOG_FILE} 2>&1
			;;
		2)
			echo_date "🔁 重启 IPTV Proxy（$(mode_label)）" >> ${LOG_FILE}
			dbus set iptvproxy_enable=1
			iptvproxy_enable=1
			start_service >> ${LOG_FILE} 2>&1
			;;
		*)
			echo_date "⏹ 关闭 IPTV Proxy" >> ${LOG_FILE}
			stop_service >> ${LOG_FILE} 2>&1
			;;
		esac
		echo ${TERM_STR} >> ${LOG_FILE}
		unset_lock
		;;

	# 关闭路由器自身的组播路由（改 nvram，一键操作）
	mr_off)
		set_lock "$1"
		: > ${LOG_FILE}
		http_response "$1"
		echo_date "🚫 关闭路由器自身的组播路由..." >> ${LOG_FILE}
		_OLD_MR=$(nvram get mr_enable_x)
		nvram set mr_enable_x=0
		nvram commit
		echo "    mr_enable_x: ${_OLD_MR:-空} → $(nvram get mr_enable_x)" >> ${LOG_FILE}
		killall igmpproxy >/dev/null 2>&1
		sleep 1
		if [ -n "$(pidof igmpproxy)" ]; then
			echo "    ⚠️ 仍有进程没退出，已强制结束" >> ${LOG_FILE}
			killall -9 igmpproxy >/dev/null 2>&1
		fi
		echo "    ✅ 完成，现在可以点「开启」接管路由器的组播路由了" >> ${LOG_FILE}
		echo ${TERM_STR} >> ${LOG_FILE}
		unset_lock
		;;

	# 诊断日志：给用户一键收集全部现场
	# 排版约定（网页上的日志框不能横向滚动，超长的行会被直接裁掉）：
	#   * 正文不再逐行打时间戳，时间只在报告头出现一次
	#   * 每节 = 节标题 + 一条分隔线，字段统一缩进 2 格
	#   * 字段名手工补空格到 13 显示列（中文按 2 列算），冒号才对得齐
	#   * 仍然过长的行由 wrap_text 折行
	log)
		: > ${LOG_FILE}
		http_response "$1"
		apply_defaults
		{
			echo "===================================================================================="
			echo "  IPTV Proxy 诊断报告"
			echo "  生成时间     : $(TZ=UTC-8 date +'%Y-%m-%d %H:%M:%S')"
			echo "  插件版本     : v${PLUGIN_VER}"
			echo "===================================================================================="
			echo ""
			echo "[1/3] 插件设置"
			echo "------------------------------------------------------------------------------------"
			echo "  接管脚本     : ${BASE}"
			echo "  配置文件     : ${CONF}"
			if [ -n "${iptvproxy_upstream}" ]; then
				echo "  上游接口     : ${iptvproxy_upstream}（手动指定）"
			else
				_pu=$(preferred_upstream)
				if [ -n "${_pu}" ]; then
					echo "  上游接口     : （自动探测）→ ${_pu}"
				else
					echo "  上游接口     : （自动探测）→ 未探测到可用接口"
				fi
			fi
			echo "  固件接口字段 : iptv_ifname=$(nvram get iptv_ifname 2>/dev/null) wan0_ifname=$(nvram get wan0_ifname 2>/dev/null) wan_ifname=$(nvram get wan_ifname 2>/dev/null)"
			echo "  多服务 WAN   : mr_mswan_idx=$(nvram get mr_mswan_idx 2>/dev/null) wan_unit=$(nvram get wan_unit 2>/dev/null) switch_wantag=$(nvram get switch_wantag 2>/dev/null)"
			echo "  代理模式     : $(mode_label)"
			echo "  下游接口     : ${iptvproxy_downstream:-（自动：nvram lan_ifname）}"
			if mode_is_udp; then
				echo "  UDP 代理端口 : ${iptvproxy_udpxy_port}"
				echo "  UDP 客户端数 : ${iptvproxy_udpxy_clients}"
				_ulp=$(nvram get lan_ipaddr 2>/dev/null)
				[ -n "${_ulp}" ] || _ulp=$(iface_addr "$(udpxy_downstream_iface)")
				if [ -n "${_ulp}" ]; then
					echo "  UDP 播放地址 : http://${_ulp}:${iptvproxy_udpxy_port}/udp/<组播地址>:<端口>/"
				fi
			else
				echo "  组播源网段   : ${iptvproxy_altnet}"
				echo "  快速换台     : $(onoff ${iptvproxy_quickleave})"
				echo "  强制接管     : $(onoff ${iptvproxy_force})"
			fi
			echo "  防火墙放行   : $(onoff ${iptvproxy_firewall})"
			if [ "${iptvproxy_rpfilter}" = "1" ]; then
				echo "  反向路径过滤 : 已关闭（上游接口的 rp_filter 置 0）"
			else
				echo "  反向路径过滤 : 未动（沿用固件的 rp_filter 设置）"
			fi
			if [ "${iptvproxy_watchdog}" = "1" ]; then
				echo "  实时进程守护 : 开（同一个 perp 服务按模式 exec igmpproxy 或 udpxy）"
			else
				echo "  实时进程守护 : 关（只在点「开启」时拉起一次）"
			fi
			echo "  当前状态     : $(active_status_text)"
			echo ""
			echo "[2/3] 运行现场"
			echo "------------------------------------------------------------------------------------"
			if mode_is_udp; then
				echo "  UDP Proxy   : $(active_status_text)"
				_up_pids=$(list_udpxy_pids)
				if [ -n "${_up_pids}" ]; then
					echo "  系统 udpxy  : $(echo ${_up_pids} | tr '\n' ' ')"
				else
					echo "  系统 udpxy  : （无）"
				fi
				if [ -f "${UDPXY_LOG}" ]; then
					echo "  udpxy 日志尾部:"
					tail -n 20 "${UDPXY_LOG}" | sed 's/^/    /'
				fi
			else
				igmp_base status
			fi
			_atxt=""
			for _i in $(ls /sys/class/net 2>/dev/null); do
				case "${_i}" in lo|bonding_masters) continue ;; esac
				_ai=$(iface_addr "${_i}")
				[ -n "${_ai}" ] && _atxt="${_atxt} ${_i}=${_ai}" || _atxt="${_atxt} ${_i}=无IPv4"
			done
			echo "  接口地址     :${_atxt}"
			echo ""
			echo "[3/3] 配置文件内容"
			echo "------------------------------------------------------------------------------------"
			if [ -f ${CONF} ]; then
				sed 's/^/  /' ${CONF}
			else
				echo "  （不存在）"
			fi
			echo ""
			echo "===================================================================================="
		} 2>&1 | wrap_text >> ${LOG_FILE}
		echo ${TERM_STR} >> ${LOG_FILE}
		;;

	# 插件版本（命令行 / API 查询用，页面标题的版本号来自 dbus 的 iptvproxy_version）
	version)
		http_response "v${PLUGIN_VER}"
		;;

	# 页面下拉框的可用接口列表：上游候选|下游候选
	ifaces)
		http_response "$(iface_candidates)"
		;;

	# 页面状态栏
	status)
		# | 分隔：运行状态 / 上下游流向 / 进程守护 / 当前模式 / UDP 播放地址
		_u=""; _d=""
		if [ -f "${FLOW_FILE}" ]; then
			_u=$(cut -d'|' -f1 "${FLOW_FILE}" 2>/dev/null)
			_d=$(cut -d'|' -f2 "${FLOW_FILE}" 2>/dev/null)
		fi
		[ -n "${_u}" ] || _u=$(awk '/^phyint .*upstream/{print $2}' ${CONF} 2>/dev/null)
		[ -n "${_d}" ] || _d=$(awk '/^phyint .*downstream/{print $2}' ${CONF} 2>/dev/null)
		if [ -n "${_u}" ] && [ -n "${_d}" ]; then
			_if="${_u} → ${_d}"
		else
			_if=""
		fi
		_ret="⏹ 未启用"; _wd="未启用"; _play=""
		if [ "${iptvproxy_enable}" = "1" ]; then
			if mode_is_udp; then
				_pid=$(list_ours_udpxy | awk 'NR==1{print}')
				[ -n "${_pid}" ] && _ret="✅ UDP Proxy 运行中（PID ${_pid}）" || _ret="❌ UDP Proxy 未运行（可点「诊断日志」查看原因）"
				_ulp=$(nvram get lan_ipaddr 2>/dev/null)
				[ -n "${_ulp}" ] && _play="http://${_ulp}:${iptvproxy_udpxy_port}/udp/组播地址:端口/"
			else
				_pid=$(list_ours_igmp | awk 'NR==1{print}')
				[ -n "${_pid}" ] && _ret="✅ IGMP Proxy 运行中（PID ${_pid}）" || _ret="❌ IGMP Proxy 未运行（可点「诊断日志」查看原因）"
			fi
			if [ "${iptvproxy_watchdog}" != "1" ]; then
				_wd="未启用"
			elif perp_service_up; then
				_wd="正常"
			else
				_wd="异常"
			fi
		fi
		http_response "${_ret}|${_if}|${_wd}|$(mode_label)|${_play}"
		;;

	esac
	;;
esac

exit 0

