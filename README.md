# MT7922AirLink

Native macOS driver for MediaTek MT7922. Standalone, zero dependencies.

**Bluetooth Driver:** [MT7922Bluetooth](https://github.com/angus666888/MT7922Bluetooth)

---

> [!IMPORTANT]
> **项目归档与迁移说明**：本驱动功能已趋完善并进入稳定状态，现已归档。后续更新及更多无线网卡驱动已迁移至 **[Macos26Wifi-AirLink](https://github.com/angus666888/Macos26Wifi-AirLink)**。如遇问题请通过 Issue 反馈，确认后将予以修复。

> [!WARNING]
> **更新与替换驱动必读**：本驱动涉及固件加载。由于 macOS 下 FAT32 分区存在缓存机制问题，替换驱动时**请务必先删除旧驱动并清空废纸篓，再复制新驱动**。直接覆盖可能导致开机 Kernel Panic 或固件加载异常，进而引发网卡死锁。若不慎触发死锁，请切换至 Windows 系统刷新硬件状态后再返回 macOS。

> [!NOTE]
> 使用前请先确认网卡的 PCIe `VID:PID`。若设备命中 `14c3:7922`，请参阅文末的 [14c3:7922 设备说明](#14c37922-设备说明)。

---

## Overview

MT7922AirLink 为 MediaTek MT7922 无线网卡提供完全原生的 macOS 体验。所有驱动组件均为独立实现，不依赖任何第三方框架或注入工具。

* **独家 RoC 调度**：支持**非 149 信道** Wi-Fi 环境下的并发隔空投送，传输不断网且速率可达 20 MB/s 以上；149 信道下同样保持高速稳定。
* **推荐系统**：建议使用 **macOS 26 及以上版本**，以获得最佳稳定性与性能表现。
* **Wi-Fi 6 (802.11ax)**：原生支持 80 MHz 2SS HE AWDL 高速连接，不阻断常规 Wi-Fi 通信，日常收发与大流量吞吐稳定；常规数据链路 160 MHz 频宽暂待完整测试（社区反馈可用）。
* **AirDrop (iOS 18)**：传统隔空投送协议，已修复，双向收发正常。
* **AirDrop (iOS 27)**：QUIC 隔空投送协议，支持双向高速稳定传输。
* **电源管理**：支持 PCIe ASPM（L1 / L1.1 / L1.2）及空闲动态轮询退避，有效降低待机唤醒与空载功耗。

---

## Architecture & References

本项目底层接口与固件参考或源自开源 Linux 生态：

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

本项目早期版本由作者独立开发，后期曾有数日由 **Xelon233** 协助开发（因本人懒得提交代码挂 Contributor，特此说明致谢）。

---

## License & Legal

Copyright © Angus. All Rights Reserved.

本项目为**闭源免费发布（Closed-Source / Freeware）**，请在使用前仔细阅读并遵守以下条款：

1. **允许使用**：本项目**不公开源代码**，仅提供编译完成的 `.kext` 驱动文件，免费供个人学习与日常使用。
2. **禁止反编译与逆向工程**：未经作者本人明确同意，**严禁对本驱动（`.kext` 及其内部二进制文件）进行任何形式的反编译、反汇编、逆向工程、二进制修补或代码提取**。如有反编译或安全审计等需求，必须事先联系并征得作者同意。
3. **禁止篡改与未经授权的商业分发**：严禁随意修改驱动包内的任何文件，严禁未经授权用于商业用途或打包冒名二次分发；因擅自修改驱动文件引发的系统崩溃、硬件死锁或其他任何问题，后果自负。
