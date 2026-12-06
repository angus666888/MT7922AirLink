# MT7922AirLink

Native macOS driver for MediaTek MT7922. Standalone, zero dependencies.

**Bluetooth Driver:** [MT7922Bluetooth](https://github.com/angus666888/MT7922Bluetooth)

---

> [!WARNING]
> **更新与替换驱动必读**：本驱动涉及固件加载，由于 macOS 下 FAT32 分区存在缓存机制问题，替换驱动时**请务必先删除旧驱动并清空废纸篓，再将新驱动复制进去**。直接覆盖可能导致开机 Kernel Panic 或固件加载异常，进而引发网卡死锁。若不慎触发死锁，请切换至 Windows 系统刷新硬件状态后再返回 macOS。

> [!IMPORTANT]
> 使用前请先确认网卡的 PCIe `VID:PID`。若设备命中 `14c3:7922`，请参阅文末的 [14c3:7922 设备说明](#14c37922-设备说明)。

---

## Overview

MT7922AirLink 为 MT7922 无线网卡提供完全原生的 macOS 体验。所有驱动组件均为独立实现，不依赖任何第三方框架或注入工具。

* **推荐系统**：建议使用 **macOS 26 及以上版本**，以获得最佳的稳定性与性能表现。
* **AirDrop (iOS 18)**：传统隔空投送协议，已修复。
* **AirDrop (iOS 27)**：QUIC 隔空投送协议，稳定且高速。

---

## Architecture & References

本项目底层接口与固件均参考或源自开源 Linux 生态：

| Component | Source | Notes |
| :--- | :--- | :--- |
| **Wi-Fi** | `linux/mt76` | 仅参考 MT7922 固件接口及固定寄存器地址等信息 |
| **Bluetooth** | `linux/bluetooth/btmtk.c`<br>`linux/bluetooth/btusb.c` | 仅作为蓝牙驱动实现参考 |
| **Firmware** | `linux-firmware` | Wi-Fi 与蓝牙固件均直接基于原版，未作任何修改 |

---

## 14c3:7922 设备说明

由于系统自带的 `Sunrise` 驱动会抢占 `14c3:7922` 设备，请留意以下行为与处理方式：

1. **默认容错**：本驱动已内置加载容错机制，常规情况下无需额外配置 SSDT 即可正常使用。
2. **睡眠 Panic 处理**：若系统在睡眠唤醒后出现内核崩溃（Kernel Panic），请按照仓库内 `f*cksunrise.txt` 的说明修改 SSDT，并将其添加至 OpenCore 中加载。

---

## Credits

本项目早期版本由作者独立开发，后期版本有几天 **Xelon233** 协助开发（因他本人懒得提交代码挂 Contributor，特此说明致谢）。

---

## Legal

请尊重作者版权。严禁随意更改驱动包内的任何文件，否则由此引发的一切后果自负。
