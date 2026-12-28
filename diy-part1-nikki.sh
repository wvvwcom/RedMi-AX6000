#!/bin/bash
# diy-part1.sh: OpenWrt DIY script part 1 (Before Update feeds)

# 添加 Nikki 放在首行 优先使用仓库自带的包
sed -i '1i src-git nikki https://github.com/nikkinikki-org/OpenWrt-nikki.git' feeds.conf.default

# 添加 Vantage 主题 + 仪表盘源码仓库（官方推荐 src-git feed 方式）
echo 'src-git vantage https://github.com/anothaDev/luci-theme-vantage.git' >> feeds.conf.default

# 添加 TimeControl
echo 'src-git timecontrol https://github.com/sirpdboy/luci-app-timecontrol.git' >> feeds.conf.default

echo "diy-part1.sh 执行完成：已添加 Nikki Vantage TimeControl"
