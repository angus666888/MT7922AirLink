# 14c3:7922 防抢占配置指南

本文档提供两种配置方案，用于防止 `14c3:7922` 设备在系统睡眠唤醒后被 `AppleSunriseWLAN.dext` 抢占，从而避免内核崩溃（Kernel Panic）。

---

## 前置步骤：获取网卡 ACPI 路径

以下两种方案任选其一，获取无线网卡的 `acpi-path`：

* **方式 A（直接查阅 DSDT）**：反编译本机 DSDT，定位无线网卡对应的 PCIe 节点路径。
* **方式 B（终端指令查询）**：在终端中运行以下命令（安装驱动前后均可执行）：

```bash
ioreg -lw0 -p IODeviceTree | awk '/<class IOPCIDevice/{blk=$0"\n"; next} blk{blk=blk$0"\n"; if($0 ~ /^[| ]*\}/){if(blk ~ /pci14c3,|c3140000/){print blk} blk=""}}' | grep -E '(\+-o|acpi-path|IOName|vendor-id|device-id|pcidebug)'
```

在输出结果中找到 `acpi-path` 字段，示例如下：

```text
"acpi-path" = "IOACPIPlane:/_SB/PCI0@0/RP14@1d0005/PXSX@0"
```

---

## 方法一：修改并加载 SSDT

### 1. 转换 ACPI 路径格式

将获取到的 `acpi-path` 去掉开头的 `IOACPIPlane:/` 以及每段 `@` 后的内容，并将 `/` 替换为 `.`：

```text
IOACPIPlane:/_SB/PCI0@0/RP14@1d0005/PXSX@0  →  _SB.PCI0.RP14.PXSX
```

### 2. 修改 DSL 文件

打开 `MTProofSR.dsl`，将路径替换为你的实际设备路径。注意修改**两处 `External`**（两行层级不同，且 `_SB_` 带有下划线）以及**一处 `Scope`**：

```asl
External (_SB_.PCI0.RP14, DeviceObj)
External (_SB_.PCI0.RP14.PXSX, DeviceObj)
Scope (_SB_.PCI0.RP14.PXSX)
```

> [!NOTE]
> 若查出的 `acpi-path` 仅到 `RPxx` 为止，没有末端的 `PXSX` 或 `WLAN` 子节点，请改在 `Scope (_SB.PCI0.RPxx)` 下新建 `Device (ARPT) { Name (_ADR, 0x00000000) ... }`，或直接改用下方的**方法二**。

### 3. 编译并启用

1. 使用 **MaciASL** 将文件另存为 `ACPI Machine Language Binary (.aml)`，或在终端执行：
   ```bash
   iasl SSDT-MT7922-Spoof0616.dsl
   ```
2. 将生成的 `.aml` 文件放入 `EFI/OC/ACPI/` 目录。
3. 在 `config.plist` → `ACPI` → `Add` 中添加并启用该条目。

---

## 方法二：通过 OpenCore DeviceProperties 注入

### 1. 转换 PCI 设备路径

在 `acpi-path` 的基础上，提取每段 `@` 后的十六进制数值进行转换：

* `RP14@1d0005` → 高位 `1d`、低 4 位 `0005` → `Pci(0x1D,0x5)`
* `PXSX@0` → 高位 `0`、低位 `0` → `Pci(0x0,0x0)`

拼接得到最终的 PCI 路径：

```text
PciRoot(0x0)/Pci(0x1D,0x5)/Pci(0x0,0x0)
```

### 2. 添加设备属性

在 `config.plist` → `DeviceProperties` → `Add` 中新建上述 PCI 路径节点，并添加以下两项属性：

| Key | Type | Value |
| :--- | :--- | :--- |
| `device-id` | `Data` | `16060000` |
| `compatible` | `String` | `pci14c3,616` |
