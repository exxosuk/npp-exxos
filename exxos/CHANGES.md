# npp-exxos build log

## 8.9.9.1 build 1 - 22 December 2026
Based on the official v8.9.9.1.
- Local and removable drives get up to 30 seconds to answer (setting: 3 to 120). Network drives keep 3 seconds.
- A drive or network PC that did not answer is taken as missing for the next 30 seconds, so several tabs on it do not each wait.
- The text of all open tabs is kept in textcopies, and used at start-up when the file cannot be found.
- Choosing Keep for a missing file makes a backup at once.
- Windows' own "No Disk" box is suppressed.
- Official automatic updater switched off.

Tested: 21 checks under Wine set to Windows 7 (drive removed and put back, file changed meanwhile, edit and save after the drive is
back, 7 second drive, dead network PC with 3 tabs), and the installer over an existing copy, clean, and uninstalled.
Not tested on any Windows later than 7.
