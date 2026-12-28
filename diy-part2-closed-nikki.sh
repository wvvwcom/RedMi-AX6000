#!/bin/bash
# diy-part2-closed.sh: 闭源驱动版 DIY script part 2（与 diy-part2.sh 相同，
#   差别只有 99-custom-settings 里的第 3 步：闭源驱动不走标准 uci wireless，
#   WiFi 的 SSID/密码刷完后在 LuCI → MTK WiFi 里改。
#   另：rebase 自带的 firewall4 是 2025-03-17 旧版，FullCone 补丁本来就能打上，
#   下面的按版本替换逻辑不会触发，留着只是防上游以后升级 firewall4。)

# 修改默认 IP、主机名
sed -i 's/192.168.1.1/192.168.10.1/g' package/base-files/files/bin/config_generate
sed -i 's/192.168.6.1/192.168.10.1/g' package/base-files/files/bin/config_generate
sed -i 's/OpenWrt/Redmi-AX6000/g' package/base-files/files/bin/config_generate

# 替换默认主题为luci-theme-vantage
sed -i 's/luci-theme-bootstrap/luci-theme-vantage/g' feeds/luci/collections/luci-light/Makefile

# firewall4 FullCone 补丁：25.12（master）的 firewall4 已升级到 2026-11-08，
# 上游删掉了 config 里的 disable_ipv6 行，自带旧补丁第一块打不上导致编译失败；
# 只有新版才用仓库里重做过的补丁替换，24.10 保持原样不动
if grep -q "^PKG_SOURCE_DATE:=2026-11-08" package/network/config/firewall4/Makefile 2>/dev/null; then
  cp "${GITHUB_WORKSPACE:-..}/patches/001-firewall4-add-support-for-fullcone-nat.patch" package/network/config/firewall4/patches/001-firewall4-add-support-for-fullcone-nat.patch
  echo "已替换 firewall4 FullCone 补丁为适配新版（2026-11-08）的版本"
fi

# ==================== 注入你的私人定制配置 ====================
mkdir -p package/base-files/files/etc/uci-defaults

cat << "EOF" > package/base-files/files/etc/uci-defaults/99-custom-settings
#!/bin/sh

# 1. 设置后台登录密码 (851129)
echo -e "password\npassword" | passwd root

# 2. 设置 WAN 口为 PPPoE 拨号
uci set network.wan.proto='pppoe'
uci set network.wan.username='GZFTH1696959730073600@16900.gd'
uci set network.wan.password='123456'
uci commit network

# 3. WiFi：闭源驱动版不走标准 uci wireless（mtwifi 用自家的 wifi-profile 配置），
#    上面那套 uci 设置写了也不生效，所以这里不写；刷完后在 LuCI → MTK WiFi 里改名称和密码。
#    注意：首次开机 WiFi 名称/密码是驱动默认 profile 的值，不是 OpenWrt_2.4G/5G。

# 4. 强制设置中文界面 + 上海时区
uci set luci.main.lang='zh_cn'
uci set system.@system[0].timezone='CST-8'
uci set system.@system[0].zonename='Asia/Shanghai'
uci commit luci
uci commit system

# 5. 重新加载服务使配置生效
/etc/init.d/network restart

echo "99-custom-settings 执行完成：拨号、WiFi分离、中文界面"
exit 0
EOF

# 给生成的脚本赋予执行权限
chmod +x package/base-files/files/etc/uci-defaults/99-custom-settings

echo "diy-part2-closed.sh 执行完成：已成功注入最终定制逻辑！"
