#!/bin/sh
#===============================================================================
# IPTV Proxy —— 软件中心插件安装脚本
#
# 插件统一管理 IGMP Proxy 与 UDP Proxy（udpxy），二选一运行。
# 从旧的「IGMP Proxy / igmpproxy」插件升级时会保留原设置并迁移到新 dbus 键。
#===============================================================================

source /jffs/softcenter/scripts/base.sh
eval `dbus export iptvproxy_`
alias echo_date='echo 【$(TZ=UTC-8 date -R +%Y年%m月%d日\ %X)】:'
MODULE=iptvproxy
DIR=$(cd "$(dirname "$0")" && pwd)

set_skin(){
	local UI_TYPE=ASUSWRT
	local SC_SKIN=$(nvram get sc_skin)
	local SWRT_SKIN=$(nvram get swrt_skin)
	local TS_FLAG=$(grep -o "2ED9C3" /www/css/difference.css 2>/dev/null|head -n1)
	local ROG_FLAG=$(cat /www/form_style.css|grep -A1 ".tab_NW:hover{"|grep "background"|grep -o "2071044")
	local TUF_FLAG=$(cat /www/form_style.css|grep -A1 ".tab_NW:hover{"|grep "background"|grep -o "D0982C")
	if [ -n "${SWRT_SKIN}" ];then
		if [ "ts" == "${SWRT_SKIN}" ];then
			UI_TYPE="TS"
		elif [ "rog" == "${SWRT_SKIN}" ];then
			UI_TYPE="ROG"
		elif [ "tuf" == "${SWRT_SKIN}" ];then
			UI_TYPE="TUF"
		elif [ "swrt" == "${SWRT_SKIN}" ];then
			UI_TYPE="SWRT"
		fi
	elif [ -n "${TS_FLAG}" ];then
		UI_TYPE="TS"
	elif [ -n "${ROG_FLAG}" ];then
		UI_TYPE="ROG"
	elif [ -n "${TUF_FLAG}" ];then
		UI_TYPE="TUF"
	fi
	if [ -z "${SC_SKIN}" -o "${SC_SKIN}" != "${UI_TYPE}" ];then
		nvram set sc_skin="${UI_TYPE}"
		nvram commit
	fi
}

exit_install(){
	local state=$1
	case $state in
		1)
			rm -rf /tmp/${MODULE}* >/dev/null 2>&1
			exit 1
			;;
		0|*)
			rm -rf /tmp/${MODULE}* >/dev/null 2>&1
			exit 0
			;;
	esac
}

install_now(){
	# default value
	local TITLE="IPTV Proxy"
	local DESCR="统一管理 IGMP Proxy 与 UDP Proxy（udpxy），把运营商 IPTV 组播转发进内网或转成 HTTP 单播播放"
	local PLVER=$(cat ${DIR}/version)
	local _HAS_IGMP _HAS_UDP

	if [ ! -d "/jffs/softcenter" ] ; then
		echo_date "你的固件不适配，无法安装此插件包，请正确选择插件包！"
		exit_install 1
	fi
	echo_date "========================================================================"
	echo_date "                        IPTV Proxy 插件安装"
	echo_date "========================================================================"

	#-------------------------- 1. 固件能力检查 -----------------------------------
	_HAS_IGMP=0
	_HAS_UDP=0
	[ -x /usr/sbin/igmpproxy ] && _HAS_IGMP=1
	[ -x /usr/sbin/udpxy ] && _HAS_UDP=1
	if [ "${_HAS_IGMP}" = "0" ] && [ "${_HAS_UDP}" = "0" ]; then
		echo_date "❌ 本机固件里既没有 /usr/sbin/igmpproxy 也没有 /usr/sbin/udpxy，无法安装！"
		exit_install 1
	fi
	[ "${_HAS_IGMP}" = "1" ] && echo_date "✅ 固件自带 /usr/sbin/igmpproxy，可用 IGMP 模式"
	[ "${_HAS_UDP}" = "1" ] && echo_date "✅ 固件自带 /usr/sbin/udpxy，可用 UDP 模式"
	if [ ! -x /usr/sbin/iptables ] && [ ! -x /usr/sbin/iptables-multi ] && [ ! -x /usr/sbin/iptables-legacy ]; then
		echo_date "❌ 找不到 iptables，无法安装！"
		exit_install 1
	fi
	# stop before install
	if [ "$iptvproxy_enable" == "1" -a -f "/jffs/softcenter/scripts/iptvproxy_config.sh" ];then
		echo_date "安装前先关闭插件..."
		/jffs/softcenter/scripts/iptvproxy_config.sh stop
	fi
	# remove before install
	rm -rf /jffs/softcenter/res/icon-${MODULE}.png >/dev/null 2>&1
	rm -rf /jffs/softcenter/scripts/${MODULE}_* >/dev/null 2>&1
	rm -rf /jffs/softcenter/scripts/${MODULE}-* >/dev/null 2>&1
	rm -rf /jffs/softcenter/scripts/uninstall_${MODULE}.sh >/dev/null 2>&1
	rm -rf /jffs/softcenter/webs/Module_${MODULE}.asp >/dev/null 2>&1
	find /jffs/softcenter/init.d -name "*${MODULE}*" | xargs rm -rf	

	# install file
	echo_date "安装插件相关文件"
	mkdir -p /jffs/softcenter/configs/${MODULE}
	cp -f ${DIR}/scripts/${MODULE}-base.sh   /jffs/softcenter/scripts/${MODULE}-base.sh
	cp -f ${DIR}/scripts/${MODULE}_config.sh /jffs/softcenter/scripts/${MODULE}_config.sh
	cp -f ${DIR}/webs/Module_${MODULE}.asp   /jffs/softcenter/webs/Module_${MODULE}.asp
	cp -f ${DIR}/res/icon-${MODULE}.png /jffs/softcenter/res/icon-${MODULE}.png
	cp -f ${DIR}/uninstall.sh /jffs/softcenter/scripts/uninstall_${MODULE}.sh
	ln -sf /jffs/softcenter/scripts/${MODULE}_config.sh /jffs/softcenter/init.d/S99${MODULE}.sh
	ln -sf /jffs/softcenter/scripts/${MODULE}_config.sh /jffs/softcenter/init.d/N99${MODULE}.sh

	# Permissions
	chmod +x /jffs/softcenter/scripts/${MODULE}-base.sh
	chmod +x /jffs/softcenter/scripts/${MODULE}_config.sh
	chmod +x /jffs/softcenter/scripts/uninstall_${MODULE}.sh
	chmod +x /jffs/softcenter/init.d/S99${MODULE}.sh /jffs/softcenter/init.d/N99${MODULE}.sh

	# intall different UI
	set_skin

	# dbus value
	echo_date "设置插件默认参数..."
	dbus set ${MODULE}_version="${PLVER}"
	dbus set softcenter_module_${MODULE}_version="${PLVER}"
	dbus set softcenter_module_${MODULE}_install="1"
	dbus set softcenter_module_${MODULE}_name="${MODULE}"
	dbus set softcenter_module_${MODULE}_title="${TITLE}"
	dbus set softcenter_module_${MODULE}_description="${DESCR}"

	#-------------------------- 5. 默认设置 ---------------------------------------
	# 模式按迁移结果/固件能力给一个合理默认；端口与客户端数补默认值。
	if [ "$iptvproxy_mode" != "igmp" ] && [ "$iptvproxy_mode" != "udp" ];then
		if [ "${_HAS_IGMP}" == "1" ];then
			dbus set iptvproxy_mode=igmp
		else
			dbus set iptvproxy_mode=udp
		fi
	fi
	[ -z "$iptvproxy_udpxy_port" ] && dbus set iptvproxy_udpxy_port="4022"
	[ -z "$iptvproxy_udpxy_clients" ] && dbus set iptvproxy_udpxy_clients="10"
	[ -z "$iptvproxy_enable" ] && dbus set iptvproxy_enable="0"
	[ -z "$iptvproxy_watchdog" ] && dbus set iptvproxy_watchdog="1"
	[ -z "$iptvproxy_quickleave" ] && dbus set iptvproxy_quickleave="1"
	[ -z "$iptvproxy_firewall" ] && dbus set iptvproxy_firewall="1"
	[ -z "$iptvproxy_rpfilter" ] && dbus set iptvproxy_rpfilter="1"
	[ -z "$iptvproxy_force" ] && dbus set iptvproxy_force="0"
	[ -z "$iptvproxy_altnet" ] && dbus set iptvproxy_altnet="0.0.0.0/0"

	# perp 目录：IGMP/UDP 两种模式共用一个服务
	perpctl -b /jffs/softcenter/perp d ${MODULE} >/dev/null 2>&1
	rm -rf /jffs/softcenter/perp/${MODULE}
	mkdir -p /jffs/softcenter/perp/${MODULE}
	chmod +t /jffs/softcenter/perp/${MODULE}
	# start after install
	if [ "$iptvproxy_enable" == "1" -a -f "/jffs/softcenter/scripts/iptvproxy_config.sh" ];then
		echo_date "重新开启插件..."
		/jffs/softcenter/scripts/iptvproxy_config.sh restart
	fi

	# finish
	echo_date "${TITLE}插件安装完毕！"
	echo_date "   打开 软件中心 → IPTV Proxy，选择 IGMP Proxy 或 UDP Proxy 模式。"
	echo_date "========================================================================"
	exit_install
}

install(){
	install_now
}

install

