# MT7922AirLink
完全原生体验的MT7922Macos驱动，所有驱动均无依赖。尊重版权，不要随意更改驱动内文件，否则后果自负。

蓝牙在：https://github.com/angus666888/MT7922Bluetooth

ios18采用传统隔空投送，稳定性不佳（怪苹果去，我ios27投18都失败）

ios27采用quic隔空投送，稳定，高速。

如果想获得最佳体验，建议使用os26+

本项目

wifi部分仅基于linux/mt76获得相关MT7922固件接口以及固定寄存器地址等信息

蓝牙部分仅基于linux/bluetooth/btmtk.c与linux/bluetooth/btusb.c

关于固件基于linux-firmware，wifi蓝牙固件均如此，未进行修改
