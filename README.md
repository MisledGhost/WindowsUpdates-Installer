# Windows Updates Installer

**Version:** 1.0.0 | **Author:** MisledGhost

A PowerShell utility for installing applicable Windows and Microsoft product updates using the third-party PSWindowsUpdate module. Intended for interactive administration of Windows workstations and servers.

## Features

- Automatically installs PSWindowsUpdate and the NuGet provider if needed.
- Registers Microsoft Update to discover applicable updates for other Microsoft products.
- Automatically accepts offered updates and displays verbose activity.
- Suppresses automatic reboot requested by the update command and reports pending reboot status.
- Supports launching from Windows PowerShell 5.1 or PowerShell 7 (delegates to Windows PowerShell 5.1).
- Returns exit code 1 for caught terminating errors and 0 when the update command completes.

## Requirements

- Windows with Windows PowerShell 5.1 available; PowerShell 7 is optional.
- Administrator privileges.
- Access to PowerShell Gallery for initial dependency installation and to the configured update services.
- An execution policy that permits running the script.

Intended targets include Windows 10/11 and Windows Server 2019/2022/2025, subject to OS servicing eligibility and module compatibility. This release has not been runtime-tested on those platforms.

## Usage

Download or clone the repository, review the script and its dependencies, then open an elevated PowerShell terminal in the repository directory:

```powershell
.\WindowsUpdates-Installer.ps1
```

If Windows blocks a downloaded script, review its contents and, only if trusted, run:

```powershell
Unblock-File -LiteralPath .\WindowsUpdates-Installer.ps1
```

The script does not bypass execution policy or permanently change repository trust settings.

## Operational considerations

- Run during an approved maintenance window. Updates may interrupt services even without a reboot.
- The script accepts all applicable updates returned by Microsoft Update without individual approval. Review your update policy before running.
- Group Policy, WSUS and other management tools may restrict update discovery or installation. The script does not override those policies.
- Microsoft Update does not necessarily offer every SQL Server cumulative update or other product patch.
- Review individual installation results: exit code 0 does not guarantee every update succeeded. Reboot suppression applies to this command, not other system policies or processes.
- PSWindowsUpdate is an external dependency, installed from PSGallery without a pinned version. Review it before production use.
- No persistent logs, scheduled tasks, or automatic reboot are created by this script.

## Troubleshooting

If the update command is missing, check the module from an elevated Windows PowerShell 5.1 session:

```powershell
Get-Module -ListAvailable PSWindowsUpdate
Import-Module PSWindowsUpdate
Get-Command Install-WindowsUpdate
```

If dependency installation fails, verify network access, repository configuration and organizational policies. Do not disable security controls to work around these restrictions.

## Contributing

Open an issue or pull request with the Windows version, PowerShell version, expected behavior and sanitized error output. Do not include credentials, internal hostnames or sensitive logs.

## License

No license has been selected yet. Public visibility alone does not grant permission to redistribute or modify this project. The author should select a license before inviting reuse.
