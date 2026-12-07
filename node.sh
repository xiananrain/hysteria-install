#!/bin/bash
# Debian 节点统一安装管理脚本: Hysteria2 + VLESS+Reality 结合版
# 仓库: xiananrain/hysteria-install (Debian / systemd)
# 结构:
#   hy2/hysteria.sh                 Hysteria2 安装管理 (已有, 不动)
#   vless/install_vless_reality.sh  VLESS+Reality 安装管理 (新增)
#   node.sh                         本文件: 统一入口, 只做转发和汇总, 不重复实现安装逻辑
#
# 一键拉取 (在 Debian 服务器上):
#   wget -N --no-check-certificate https://raw.githubusercontent.com/xiananrain/hysteria-install/main/node.sh && bash node.sh
#
# 装成快捷命令 node 后:
#   node                 打开统一菜单
#   node hy2 [命令...]   转发给 hy2, 如 node hy2 start / node hy2 status
#   node vless [命令...] 转发给 vlr, 如 node vless start / node vless logs-error
#   node install-all     先装 Hysteria2 再装 VLESS (两个菜单依次走安装流程)
#   node status          同时看 hysteria-server 和 xray 两个服务状态
#   node links           同时看两个节点的分享链接
# 安装快捷命令:
#   cp node.sh /usr/local/bin/node && chmod +x /usr/local/bin/node
#   cp hy2/hysteria.sh /usr/local/bin/hy2 && chmod +x /usr/local/bin/hy2
#   cp vless/install_vless_reality.sh /usr/local/bin/vlr && chmod +x /usr/local/bin/vlr
#
# 端口说明: Hysteria2 走 UDP, VLESS+Reality 走 TCP, 两者用同一个端口号
# (如 443) 也不冲突; 各自的端口在安装时分别输入。

export LANG=en_US.UTF-8

RED="\033[31m"
GREEN="\033[32m"
YELLOW="\033[33m"
CYAN="\033[36m"
PLAIN="\033[0m"

red()   { echo -e "\033[31m\033[01m$1\033[0m"; }
green() { echo -e "\033[32m\033[01m$1\033[0m"; }
yellow(){ echo -e "\033[33m\033[01m$1\033[0m"; }

[[ $EUID -ne 0 ]] && red "请在 root 用户下运行" && exit 1

# --- 定位两个子脚本 ---
# 优先用本文件所在仓库里的版本, 其次用已装成的 hy2 / vlr 命令,
# 都没有时从 GitHub raw 拉取到同目录下
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO="xiananrain/hysteria-install"
HY2_SCRIPT="$SCRIPT_DIR/hy2/hysteria.sh"
VLESS_SCRIPT="$SCRIPT_DIR/vless/install_vless_reality.sh"

ensure_script() {
    local kind="$1" path="$2" raw="$3" cmd="$4"
    if [[ -f "$path" ]]; then
        echo "$path"
        return 0
    fi
    if [[ -n "$cmd" ]] && command -v "$cmd" >/dev/null 2>&1; then
        command -v "$cmd"
        return 0
    fi
    yellow "本地没有 $kind 脚本, 正在从 GitHub 拉取..."
    mkdir -p "$(dirname "$path")"
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "https://raw.githubusercontent.com/$REPO/main/$raw" -o "$path" || { red "$kind 脚本拉取失败"; return 1; }
    elif command -v wget >/dev/null 2>&1; then
        wget -q --no-check-certificate "https://raw.githubusercontent.com/$REPO/main/$raw" -O "$path" || { red "$kind 脚本拉取失败"; return 1; }
    else
        red "没有 curl/wget, 无法拉取 $kind 脚本"
        return 1
    fi
    chmod +x "$path"
    echo "$path"
}

run_hy2()  { local s; s="$(ensure_script "Hysteria2" "$HY2_SCRIPT" "hy2/hysteria.sh" "hy2")" || return 1; bash "$s" "$@"; }
run_vless(){ local s; s="$(ensure_script "VLESS" "$VLESS_SCRIPT" "vless/install_vless_reality.sh" "vlr")" || return 1; bash "$s" "$@"; }

# --- 汇总功能 ---
show_status_all() {
    echo -e "${CYAN}=== Hysteria2 (hysteria-server) ===${PLAIN}"
    if systemctl is-active --quiet hysteria-server 2>/dev/null; then green "运行中"; else yellow "未运行 / 未安装"; fi
    systemctl status hysteria-server --no-pager 2>/dev/null | head -n 5 || true
    echo ""
    echo -e "${CYAN}=== VLESS (xray) ===${PLAIN}"
    if systemctl is-active --quiet xray 2>/dev/null; then green "运行中"; else yellow "未运行 / 未安装"; fi
    systemctl status xray --no-pager 2>/dev/null | head -n 5 || true
}

show_links_all() {
    echo -e "${CYAN}=== Hysteria2 分享链接 ===${PLAIN}"
    if [[ -f /root/hy/url.txt ]]; then
        cat /root/hy/url.txt
    else
        yellow "还没有 Hysteria2 链接 (/root/hy/url.txt 不存在, 先安装 Hysteria2)"
    fi
    echo ""
    echo -e "${CYAN}=== VLESS+Reality 分享链接 ===${PLAIN}"
    local found=false
    for f in ~/xray_vless_reality_link_*.txt /root/xray_vless_reality_link_*.txt; do
        [[ -f "$f" ]] || continue
        found=true
        echo "--- $f ---"
        cat "$f"
    done
    [[ "$found" = false ]] && yellow "还没有 VLESS 链接 (先安装 VLESS+Reality, 链接存在 ~/xray_vless_reality_link_<端口>.txt)"
}

install_all() {
    green "第一步: 安装 Hysteria2 节点 (在接下来的菜单里选 1 安装)"
    run_hy2 || return 1
    green "第二步: 安装 VLESS+Reality 节点 (在接下来的菜单里选 1 安装)"
    run_vless || return 1
    green "两个节点安装流程都走完了"
    show_links_all
}

show_help() {
    echo "用法: node [hy2|vless|install-all|status|links|help]"
    echo ""
    echo "  (不带参数)   打开统一菜单"
    echo "  hy2 [...]    转发给 Hysteria2, 如 node hy2 start / node hy2 status"
    echo "  vless [...]  转发给 VLESS, 如 node vless start / node vless logs-error"
    echo "  install-all  一键安装两个节点"
    echo "  status       同时看两个服务状态"
    echo "  links        同时看两个节点的分享链接"
}

# --- 统一菜单 ---
node_menu() {
    while true; do
        clear
        echo "#############################################################"
        echo -e "#          ${GREEN}Debian 节点统一安装管理${PLAIN}                      #"
        echo "#  Hysteria2 + VLESS+Reality                            #"
        echo "#############################################################"
        echo ""
        printf "  Hysteria2: %s | VLESS: %s\n" \
            "$(systemctl is-active hysteria-server 2>/dev/null || echo 未安装)" \
            "$(systemctl is-active xray 2>/dev/null || echo 未安装)"
        echo ""
        echo -e " ${GREEN}1.${PLAIN} 安装 Hysteria2 节点"
        echo -e " ${GREEN}2.${PLAIN} 安装 VLESS+Reality 节点"
        echo -e " ${GREEN}3.${PLAIN} 一键安装两个节点"
        echo " -------------"
        echo -e " ${GREEN}4.${PLAIN} 管理 Hysteria2 (hy2 菜单)"
        echo -e " ${GREEN}5.${PLAIN} 管理 VLESS+Reality (vlr 菜单)"
        echo -e " ${GREEN}6.${PLAIN} 查看两个服务状态"
        echo -e " ${GREEN}7.${PLAIN} 查看全部节点链接"
        echo " -------------"
        echo -e " ${GREEN}0.${PLAIN} 退出"
        echo ""
        read -rp "请输入选项 [0-7]: " choice
        case "$choice" in
            1) run_hy2 ;;
            2) run_vless ;;
            3) install_all ;;
            4) run_hy2 ;;
            5) run_vless ;;
            6) show_status_all; read -rp "按回车返回菜单..." _ ;;
            7) show_links_all; read -rp "按回车返回菜单..." _ ;;
            0) green "感谢使用!"; exit 0 ;;
            *) red "无效选项, 请输入 0-7"; sleep 1 ;;
        esac
    done
}

# --- 入口 ---
case "${1:-}" in
    "") node_menu ;;
    hy2) shift; run_hy2 "$@" ;;
    vless|vlr) shift; run_vless "$@" ;;
    install-all) install_all ;;
    status) show_status_all ;;
    links) show_links_all ;;
    help|--help|-h) show_help ;;
    *) red "未知命令: $1"; show_help; exit 1 ;;
esac
