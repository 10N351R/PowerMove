Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;

public static class NtApi2 {
    [DllImport("ntdll.dll")]
    public static extern uint NtRaiseHardError(
        uint ErrorStatus,
        uint NumberOfParameters,
        IntPtr UnicodeStringParameterMask,
        IntPtr Parameters,
        uint ValidResponseOptions,
        out uint Response
    );

    [DllImport("ntdll.dll")]
    public static extern uint RtlAdjustPrivilege(
        int Privilege,
        bool Enable,
        bool CurrentThread,
        out bool Enabled
    );
}
"@ -Language CSharp

# Enable privilege
[bool]$enabled = $false
[NtApi2]::RtlAdjustPrivilege(19, $true, $false, [ref]$enabled) | Out-Null

# Show popup (Abort / Retry / Ignore)
[uint32]$response = 0
$ntStatus = [NtApi2]::NtRaiseHardError([uint32]3221226336, 0, [IntPtr]::Zero, [IntPtr]::Zero, 6, [ref]$response)

Write-Host ("NtRaiseHardError returned NTSTATUS: 0x{0:X8}" -f $ntStatus)
Write-Host "User response: $response"

switch ($response) {
    0 { Write-Host "User chose: Abort" }
    1 { Write-Host "User chose: Retry" }
    2 { Write-Host "User chose: Ignore" }
    default { Write-Host "Unknown response: $response" }
}
