# 📦 Dell Command Update – Intune Win32 Deployment (Silent + Reliable Uninstall)

[![PowerShell](https://img.shields.io/badge/PowerShell-7%2B-5391FE?logo=powershell&logoColor=white)](https://learn.microsoft.com/powershell/)
[![Microsoft Intune](https://img.shields.io/badge/Microsoft%20Intune-Win32-blue?logo=microsoft)](https://learn.microsoft.com/intune/)
[![Windows](https://img.shields.io/badge/Windows-10%20%2F%2011-0078D6?logo=windows)](https://learn.microsoft.com/en-us/windows/)

## Why this approach?

Dell Command Update ist ein Spezialfall:  
Das Produkt wird zwar **intern als MSI** installiert, aber die vom Hersteller bereitgestellte Datei ist ein **EXE‑Wrapper**, der sich nicht wie klassische Vendor‑MSI‑Pakete verhält.

Daraus ergeben sich drei wichtige Punkte:

### ✔ 1. Installation via EXE funktioniert stabil und zuverlässig

Deshalb installieren wir DCU bewusst über:

    Start-Process "Dell-Command-Update-Application_*.EXE" -ArgumentList "/S" -Wait -WindowStyle Hidden

Das garantiert eine saubere System‑Installation im Intune‑Kontext.

***

### ✔ 2. Deinstallation per GUID funktioniert **nicht zuverlässig**

Obwohl DCU intern eine MSI ist und einen ProductCode besitzt, blockiert Dell bei Version 5.x den klassischen GUID‑Uninstall.

Typische Symptome:

*   `msiexec /x {GUID}` führt **nichts** aus
*   kein Fehler, kein Exitcode, keine UI
*   Uninstall läuft nur über **den tatsächlichen LocalPackage‑MSI‑Pfad**

Grund:  
Der EXE‑Wrapper setzt bei der Installation interne MSI‑Flags (z. B. ARPSYSTEMCOMPONENT, Dual‑Context, Transformen), die die GUID‑Deinstallation verhindern.

***

### ✔ 3. Lösung: Dynamische Deinstallation über die LocalPackage‑MSI

Da jede Installation eine **zufällige MSI‑Cache‑Datei** erzeugt  
(`C:\Windows\Installer\<random>.msi`),  
muss der Uninstall zur Laufzeit die **korrekte MSI‑Datei** ermitteln.

Das geschieht zuverlässig über WMI:

*   ProductCode → InstallRecord → LocalPackage
*   Wenn vorhanden → Uninstall über diese MSI
*   Funktioniert immer, unabhängig vom Cache‑Namen
*   Stabil für Intune + Unternehmenseinsatz

***

## How to use

1.  **Paketstruktur vorbereiten**

    *   `Install.ps1`
    *   `Uninstall.ps1`
    *   `Dell-Command-Update-Application_*.EXE`

    Diese drei Dateien werden in einen Ordner gelegt und mit dem **Win32 Content Prep Tool** in eine `.intunewin` verpackt.

2.  **Intune Win32‑App erstellen**
    *   Install command:  
        `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Install.ps1`
    *   Uninstall command:  
        `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Uninstall.ps1`
    *   Install behavior: **System**
    *   Gerätzuweisung je nach Bedarf

3.  **Detection Rule**
    Da DCU zuverlässig unter `Program Files (x86)` landet, nutzen wir eine einfache Pfadprüfung:

        C:\Program Files (x86)\Dell\CommandUpdate\DellCommandUpdate.exe

    Alternativ möglich: Registry‑Erkennung über den ProductCode.

***

## Troubleshooting

### 🔧 Installation klappt lokal, aber nicht in Intune

DCU muss unbedingt im **SYSTEM‑Kontext** laufen.  
Die EXE‑Installation funktioniert sonst nicht korrekt und erzeugt eine fehlerhafte MSI‑Registrierung.

→ Lösung: Intune‑Install‑Command IMMER über PowerShell + System ausführen.

***

### 🔧 GUID‑Uninstall funktioniert nicht

Das ist **normal** bei DCU 5.x.  
Dell blockiert teilweise den ProductCode‑Uninstall.

Die zuverlässigste Variante ist daher:

*   LocalPackage‑Pfad zur MSI ermitteln
*   MSI direkt deinstallieren
*   Keine EXE für Uninstall verwenden

Diese Methode ist in `Uninstall.ps1` umgesetzt.

***

### Logs (Client)

*   `C:\ProgramData\Microsoft\IntuneManagementExtension\Logs\IntuneManagementExtension.log`
*   `C:\ProgramData\Microsoft\IntuneManagementExtension\Logs\AgentExecutor.log`

***

## Repository structure

Dieses Repo enthält:

*   `Install.ps1`  
    Silent Installation über den Dell‑EXE‑Wrapper (stabil, system‑weit)

*   `Uninstall.ps1`  
    Dynamischer MSI‑Uninstall über den LocalPackage‑Pfad (GUID‑sicher)

***

## License

Released under the **MIT License**. See [LICENSE](./LICENSE).

***
