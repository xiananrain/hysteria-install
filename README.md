# Hysteria-script

Hysteria 协议一键部署脚本

## 一键脚本地址

### Hysteria 2

```shell
wget -N --no-check-certificate https://raw.githubusercontent.com/xiananrain/hysteria-install/main/hy2/hysteria.sh && bash hysteria.sh
```

## VLESS+Reality

```shell
wget -N --no-check-certificate https://raw.githubusercontent.com/xiananrain/hysteria-install/main/vless/install_vless_reality.sh && bash install_vless_reality.sh
```

```shell
cp vless/install_vless_reality.sh /usr/local/bin/vlr && chmod +x /usr/local/bin/vlr
vlr              # 打开 VLESS 菜单
vlr start        # 启动服务
vlr stop         # 停止服务
vlr restart      # 重启服务
vlr status       # 查看服务状态
vlr config       # 查看服务端配置文件（/usr/local/etc/xray/config.json）
vlr logs         # 查看实时日志（Ctrl+C 退出）
vlr logs-error   # 查看实时错误日志，只显示含 error/failed/fatal/panic 的行（Ctrl+C 退出）
```

## 快捷命令 hy2

把脚本装成系统命令后，不用每次进菜单，直接用 `hy2` 管理服务：

```shell
cp hysteria.sh /usr/local/bin/hy2
chmod +x /usr/local/bin/hy2
```

```shell
hy2              # 打开菜单
hy2 start        # 启动服务
hy2 stop         # 停止服务
hy2 restart      # 重启服务
hy2 status       # 查看服务状态
hy2 config       # 查看服务端配置文件（/etc/hysteria/config.yaml）
hy2 logs         # 查看实时日志（Ctrl+C 退出）
hy2 logs-error   # 查看实时错误日志，只显示含 error/failed/fatal/panic 的行（Ctrl+C 退出）
```

菜单里也有对应的功能：6 查看服务状态、7 查看服务端配置文件、8 查看实时日志、9 查看实时错误日志。
