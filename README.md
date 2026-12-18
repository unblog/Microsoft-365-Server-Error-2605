# Microsoft 365 Server Error 2605

A lightweight Windows batch utility (`M365_Auth_Reset.bat`) to resolve **Microsoft 365 Server Error 2605** (and related WAM/ADAL authentication loops) without manually booting into Windows Safe Mode.

## Overview

Microsoft 365 desktop applications (such as Word, Outlook, Excel, and Teams) frequently encounter **Server Error 2605** when local authentication tokens or the Windows Web Account Manager (WAM) cache become corrupted. Because Windows actively locks the `Microsoft.AAD.BrokerPlugin` system folder during normal operation, clearing it manually usually requires booting into Safe Mode.

`M365_Auth_Reset.bat` automates the entire cleanup process in a single run:

1. **Terminates Active Processes:** Force-closes running Office applications, Teams, OneDrive, and the `Microsoft.AAD.BrokerPlugin` process.
2. **Cleans Office Registry Identities:** Removes cached Office identity keys under `HKCU\Software\Microsoft\Office\16.0\Common\Identity`.
3. **Clears Local Office Caches:** Deletes the local `OneAuth` and `IdentityCache` directories.
4. **Removes Old Backups:** Cleans up any leftover `Microsoft.AAD.BrokerPlugin_cw5n1h2txyewy.old*` folders from previous resets.
5. **Schedules Boot-Time Folder Rename:** Uses the Windows Session Manager (`PendingFileRenameOperations`) to rename the locked `Microsoft.AAD.BrokerPlugin_cw5n1h2txyewy` folder during the next normal reboot—before background system processes can lock it again.

---

## Usage Instructions

1. Download or clone this repository to your local machine.
2. Save your open work in all Microsoft Office applications.
3. Right-click **`M365_Auth_Reset.bat`** and select **Run as administrator**.
   * *Note:* Administrator privileges are required to register the boot-time rename operation in `HKLM`. Make sure you launch it from the affected Windows user session so `%LOCALAPPDATA%` and `HKCU` target the right profile.
4. Wait for the script to complete all 5 steps.
5. When prompted (`Do you want to restart your PC now? (Y/N):`), press **`Y`** and **Enter** to perform a normal Windows reboot (or restart manually later).
6. After Windows restarts, open Word or Outlook and sign back in with your Microsoft 365 credentials.

---

## Troubleshooting

If Error 2605 persists after running the script and rebooting, check the following common causes:

* **Disconnect Work or School Account in Windows:**
  1. Open Windows **Settings** (`Win + I`) > **Accounts** > **Access work or school**.
  2. Select the affected Microsoft 365 account and click **Disconnect**.
  3. Reboot the PC and sign in again through Word or Outlook.
* **Clear Windows Credential Manager:**
  1. Open **Control Panel** > **Credential Manager** > **Windows Credentials**.
  2. Remove any saved entries related to `MicrosoftOffice`, `ADAL`, `MSOID`, or your M365 email address.
* **Verify TLS 1.2 / 1.3 Settings:**
  1. Press `Win + R`, type `inetcpl.cpl`, and press **Enter**.
  2. Go to the **Advanced** tab, scroll down to the Security section, and ensure **Use TLS 1.2** (and **Use TLS 1.3**, if available) is checked.
* **Check System Time & Network:**
  * Ensure **Set time automatically** is enabled in Windows Date & Time settings, as clock skew invalidates OAuth tokens.
  * Temporarily disable active VPNs, proxies, or third-party antivirus HTTPS scanning, as they can interfere with Entra ID / Azure AD token endpoints.
* **Verify Web Login:**
  * Test signing into `office.com` in a private/incognito browser window. If the web login fails as well, the issue may be caused by an upstream Microsoft service outage or an organization Conditional Access policy.

---

## License

This project is licensed under the **GNU General Public License v3.0 (GPL-3.0)**. See the `LICENSE` file in this repository for full license details.
