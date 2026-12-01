/*

 * SSDT-MT7922-Spoof0616.dsl

 *

 * Spoofs MediaTek MT7922 (PCI 14c3:7922) device-id to 0x0616 (AMD RZ616)

 * so macOS 26's native com.apple.AppleSunriseWLAN.dext

 * (IOPCIMatch: 0x792214c3 0x792314c3 0x793214c3) NEVER matches the card

 * at boot or after sleep/wake, while MT7922AirLink (which natively matches

 * 0x061614c3 / pci14c3,616) binds normally.

 *

 * HOW TO ADAPT TO YOUR MACHINE:

 *   1. Find your Wi-Fi card's ACPI path in macOS:

 *        ioreg -l -p IODeviceTree | grep -B 20 -A 5 '"14c3"'

 *      or check Hackintool -> PCIe -> ACPI Path (e.g. _SB.PCI0.RP04.PXSX

 *      or _SB.PCI0.GPP8.WLAN).

 *   2. Replace ALL occurrences of `_SB_.PCI0.RP04` / `_SB.PCI0.RP04` and

 *      `PXSX` below with your actual Root Port and child device name

 *      (e.g. `RP05` / `WLAN`).

 *      If the child node does not exist in your DSDT, change `Scope (...PXSX)`

 *      to `Scope (_SB.PCI0.RP04) { Device (ARPT) { Name (_ADR, 0x00000000) ... } }`.

 *   3. Compile to .aml with MaciASL or `iasl SSDT-MT7922-Spoof0616.dsl`.

 *   4. Place SSDT-MT7922-Spoof0616.aml into EFI/OC/ACPI/ and enable it

 *      in config.plist -> ACPI -> Add.

 */

DefinitionBlock ("", "SSDT", 2, "MT7922", "SPOOF616", 0x00001000)

{

    External (_SB_.PCI0.RP04, DeviceObj)

    External (_SB_.PCI0.RP04.PXSX, DeviceObj)



    Scope (_SB.PCI0.RP04.PXSX)

    {

        Method (_DSM, 4, NotSerialized)

        {

            If (!Arg2)

            {

                Return (Buffer (One)

                {

                    0x03

                })

            }



            If (_OSI ("Darwin"))

            {

                Return (Package (0x04)

                {

                    "device-id",

                    Buffer (0x04)

                    {

                        0x16, 0x06, 0x00, 0x00

                    },

                    "compatible",

                    Buffer ()

                    {

                        "pci14c3,616"

                    }

                })

            }



            Return (Package (0x00) {})

        }

    }

}
