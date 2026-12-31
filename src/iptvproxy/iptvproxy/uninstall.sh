#!/bin/sh
source /jffs/softcenter/scripts/base.sh
eval `dbus export iptvproxy`
alias echo_date='echo 【$(TZ=UTC-8 date -R +%Y年%m月%d日\ %X)】:'

MODULE=iptvproxy

echo_date "========================================================================"
echo_date "                        IPTV Proxy 插件卸载"
echo_date "========================================================================"

echo_date "🛑 停止 IPTV Proxy 服务..."
if [ -f /jffs/softcenter/scripts/${MODULE}_config.sh ]; then
	sh /jffs/softcenter/scripts/${MODULE}_config.sh stop >/dev/null 2>&1
fi

perpctl -b /jffs/softcenter/perp d ${MODULE} >/dev/null 2>&1
perpctl -b /jffs/softcenter/perp d ${MODULE}_udpxy >/dev/null 2>&1
rm -rf /jffs/softcenter/perp/${MODULE} /jffs/softcenter/perp/${MODULE}_udpxy

# 兜底：直接调用引擎撤掉防火墙规则与 rp_filter（config 脚本已被别的操作删掉时）
if [ -f /jffs/softcenter/scripts/${MODULE}-base.sh ]; then
	sh /jffs/softcenter/scripts/${MODULE}-base.sh down --workdir /jffs/softcenter/configs/${MODULE} \
	--conf /jffs/softcenter/configs/${MODULE}/${MODULE}.conf --state-dir /tmp/${MODULE}-run >/dev/null 2>&1
fi

echo_date "🗑  删除插件文件..."
rm -f /jffs/softcenter/init.d/S99${MODULE}.sh
rm -f /jffs/softcenter/init.d/N99${MODULE}.sh
rm -f /jffs/softcenter/scripts/${MODULE}_config.sh
rm -f /jffs/softcenter/scripts/${MODULE}-base.sh
rm -f /jffs/softcenter/webs/Module_${MODULE}.asp
rm -f /jffs/softcenter/res/icon-${MODULE}.png
rm -rf /jffs/softcenter/configs/${MODULE}
rm -rf /tmp/${MODULE} /tmp/${MODULE}-run
rm -f /tmp/upload/${MODULE}_log.txt
rm -f /var/lock/${MODULE}.lock

echo_date "🧹 清理配置记录..."
for K in enable mode watchdog quickleave firewall rpfilter force interval \
         upstream downstream altnet udpxy_port udpxy_clients version; do
	dbus remove ${MODULE}_${K} >/dev/null 2>&1
done
for K in install version name title description md5; do
	dbus remove softcenter_module_${MODULE}_${K} >/dev/null 2>&1
done

echo_date "✅ IPTV Proxy 已完全卸载！"
echo_date "========================================================================"
rm -f /jffs/softcenter/scripts/uninstall_${MODULE}.sh

