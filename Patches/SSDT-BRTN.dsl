/*
 * SSDT-BRTN.dsl — Fix F4 / F5 Brightness Keys on ASUS ExpertBook B1402CBA
 *
 * Root cause: DSDT Method (BRTN, 1, Serialized) only calls
 *   Notify (\_SB.PC00.GFX0.DD1F, Arg0)
 * when ((DIDX & 0x0F0F) == 0x0400). On macOS, DIDX is not populated by the
 * Intel Windows driver, so BRTN(0x86/0x87) silently does nothing.
 *
 * Requires OpenCore ACPI Patch:
 *   Comment: Rename Method (BRTN, 1, Serialized) to XRTN (Brightness Keys)
 *   Find:    4252544E09
 *   Replace: 5852544E09
 *   Count:   1
 */
DefinitionBlock ("", "SSDT", 2, "ASUS", "BRTN", 0x00000000)
{
    External (_SB_.PC00.GFX0.DD1F, DeviceObj)
    External (XRTN, MethodObj)

    Method (BRTN, 1, Serialized)
    {
        If (_OSI ("Darwin"))
        {
            Notify (\_SB.PC00.GFX0.DD1F, Arg0)
        }
        Else
        {
            If (CondRefOf (\XRTN))
            {
                \XRTN (Arg0)
            }
        }
    }
}
