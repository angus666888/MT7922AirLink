两个方式
方法1.使用各种方法获得你的网卡设备地址
给出如下方案：
[1]翻dsdt(高手必备，都是高手了我就给思路)
[2] 获取网卡 ACPI 路径并修改 SSDT（14c3:7922 防睡醒被 AppleSunriseWLAN.dext 抢占导致 Panic）

在终端运行以下指令（装驱动前后都可运行）：


ioreg -lw0 -p IODeviceTree | awk '/<class IOPCIDevice/{blk=$0"\n"; next} blk{blk=blk$0"\n"; if($0 ~ /^[| ]*\}/){if(blk ~ /pci14c3,|c3140000/){print blk} blk=""}}' | grep -E '(\+-o|acpi-path|IOName|vendor-id|device-id|pcidebug)'

找到输出中的 acpi-path，例如：
"acpi-path" = "IOACPIPlane:/_SB/PCI0@0/RP14@1d0005/PXSX@0"

两线[1][2]在此处会和

去掉开头的 IOACPIPlane:/ 和每段 @ 后面的内容，把 / 换成 .，得到：
_SB.PCI0.RP14.PXSX

打开 MTProofSR.dsl，修改两处 External（注意两行层级不同，且 _SB_ 带下划线）和一处 Scope：


External (_SB_.PCI0.RP14, DeviceObj)
External (_SB_.PCI0.RP14.PXSX, DeviceObj)
Scope (_SB.PCI0.RP14.PXSX)

修改完成后，用 MaciASL 另存为 ACPI Machine Language Binary (.aml)（或运行 iasl SSDT-MT7922-Spoof0616.dsl），将生成的 .aml 放入 EFI/OC/ACPI/ 并在 config.plist → ACPI → Add 中启用即可。
(注：若查出的 acpi-path 只到 RPxx、没有最后一层 PXSX/WLAN 子节点，请改在 Scope (_SB.PCI0.RPxx) 下新建 Device (ARPT) { Name (_ADR, 0x00000000) ... }，或直接在 OpenCore DeviceProperties 注入 device-id = <16060000> 和 compatible = pci14c3,616。)

方法2:
在方法一
acpi-path的基础上，规则很简单：只看每段 @ 后面的十六进制数。
那么示例得到
RP14@1d0005 → 高位 1d、低 4 位 0005 → Pci(0x1D,0x5)
PXSX@0 → 高位 0、低位 0 → Pci(0x0,0x0)

最终是PciRoot(0x0)/Pci(0x1D,0x5)/Pci(0x0,0x0)

加入下列
device-id（类型 Data）：16060000
compatible（类型 String）：pci14c3,616

