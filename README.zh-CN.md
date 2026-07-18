# weston-kiosk-idle

[English](README.md)

一个为 Weston `kiosk-shell` 补充空闲 DPMS 处理的小型模块。

Weston 核心的空闲计时器只会发送 `idle_signal`，而 `kiosk-shell` 本身不会处理
这个信号。本模块监听该信号并调用 `weston_compositor_sleep()`。键盘、鼠标或
触摸输入仍通过 libweston 原生唤醒路径重新开启输出。

## 依赖

- Weston 及与运行版本匹配的 libweston 开发头文件
- C 编译器、GNU Make 和 pkg-config
- 用于集成测试的 `timeout` 和 Weston headless backend

Arch Linux：

```sh
sudo pacman -S --needed base-devel weston
```

## 构建与测试

```sh
make
make check
```

Makefile 会自动识别已安装的版本化 pkg-config 包，例如 `libweston-15`。

## 安装

```sh
sudo make install
```

默认安装到：

```text
/usr/local/lib/weston/kiosk-idle.so
```

在所有需要空闲关屏的 Weston 配置中加载模块：

```ini
[core]
shell=kiosk
modules=/usr/local/lib/weston/kiosk-idle.so
idle-time=30
```

完整的最小 DRM 配置见 [`examples/weston.ini`](examples/weston.ini)。greetd
登录界面和用户登录后的会话通常使用不同的 Weston 配置，两边都必须加载模块。

## Weston 升级

Weston 模块依赖 libweston ABI。Weston/libweston 主版本升级后需要重新构建：

```sh
make clean all check
sudo make install
```

## 功能边界

本模块只负责在 compositor 空闲时关闭显示输出，不是锁屏器，也不提供认证或
会话安全功能。

## 许可证

MIT
