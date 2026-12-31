#!/bin/sh

MODULE="iptvproxy"
VERSION="2.1.2"
TITLE="IPTV Proxy"
DESCRIPTION="统一管理 IGMP Proxy 与 UDP Proxy（udpxy），把运营商 IPTV 组播转发进内网或转成 HTTP 单播播放"
HOME_URL="Module_iptvproxy.asp"
ARCH_LIST="arm armng arm64 mips mipsle"

# Check and include base
DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
if [ "$MODULE" == "" ]; then
	echo "module not found"
	exit 1
fi

if [ -f "$DIR/$MODULE/$MODULE/install.sh" ]; then
	echo "install script not found"
	exit 2
fi

# now include build_base.sh
. $DIR/../softcenter/build_base.sh

# change to module directory
cd $DIR

# do something here

for SC_ARCH in $ARCH_LIST
do
	#cp_arch_bin
	do_build_result
	#rm_arch_bin
done

