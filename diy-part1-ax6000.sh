#!/bin/bash
# diy-part1.sh: OpenWrt DIY script part 1 (Before Update feeds)

# 使用sed命令将kenzok8两个软件仓库插入配置文件前面，优先使用
sed -i '1i src-git kenzo https://github.com/kenzok8/openwrt-packages.git' feeds.conf.default
sed -i '2i src-git small https://github.com/kenzok8/small.git' feeds.conf.default

# 添加 TimeControl
echo 'src-git timecontrol https://github.com/sirpdboy/luci-app-timecontrol.git' >> feeds.conf.default

echo "diy-part1.sh 执行完成：已添加 kenzo small TimeControl"
