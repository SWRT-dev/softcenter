#! /bin/sh
VERSION=1.6.0
MODULE="softcenter"
ARCH_LIST="arm armng arm64 mips mipsle"
FILE_LIST="jq sc_auth perpboot perpctl perpd perphup perpls perpok perpstat tinylog"

# now include build_base.sh
. ./build_base.sh

build_package(){
chmod 755 ./softcenter/scripts/ks_app_install.sh
echo $VERSION > softcenter/.soft_ver
tar -zcvf softcenter.tar.gz softcenter
md5value=`md5sum softcenter.tar.gz|tr " " "\n"|sed -n 1p`
cat > ./version <<EOF
$VERSION
$md5value
EOF
cat version

cat > ./config.json.js <<EOF
{
"version":"$VERSION",
"md5":"$md5value",
"tar_url":"softcenter/softcenter.tar.gz",
"home_url":"https://raw.githubusercontent.com/SWRT-dev/softcenter/master"
}
EOF
mv -f version ../../$1/softcenter/version
mv -f config.json.js ../../$1/softcenter/config.json.js
mv -f softcenter.tar.gz ../../$1/softcenter/softcenter.tar.gz
python ./gen_install.py stage2 $1
rm -rf softcenter/.soft_ver
}
for SC_ARCH in $ARCH_LIST
do
	cp_arch_bin
	build_package $SC_ARCH
	rm_arch_bin
done
