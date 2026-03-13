$msi = (Get-WmiObject Win32_Product | Where-Object {
    $_.IdentifyingNumber -eq "{011F1A5C-BC85-49E6-B7EE-A9CFF8880ACB}"
}).LocalPackage

if ($msi -and (Test-Path $msi)) {
    msiexec.exe /x "$msi" /qn /norestart
}