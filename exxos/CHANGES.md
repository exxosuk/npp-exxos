# npp-exxos build log

## 8.9.9.1 build 4 - 24 December 2026
Based on the official v8.9.9.1.
- A file that vanished, was kept in the editor and is back at the next start: if its text is different, Notepad++ asks whether to reload it.
  Before, it showed the old text without a word, and saving overwrote the newer file. If the text is the same it opens as normal.
- Unsaved text could lose its backup at start-up. If the file had been changed by another program, the backup was deleted while the
  "reload?" question was on screen, so the unsaved text was only in memory. The official 8.9.9.1 does this too. The backup is now kept.

Tested under Wine set to Windows 7: full test run, and tests/rtest.sh and rg2.sh (a kept file comes back in every way we could think of).

## 8.9.9.1 build 3 - 22 December 2026
Based on the official v8.9.9.1.
- Empty floppy drive: a drive that says there is no disk in it is not asked again for 3 seconds. With a floppy tab open, start-up
  asked the drive about 25 times, and froze for as long as those took. Now 2.
- The check of the drive type is remembered for a minute, and floppy drives are not asked for it.

Tested under Wine set to Windows 7: full test run, and a simulated empty floppy drive (tests/ndtest.sh: start, switch away and back,
save), compared with the official 8.9.9.1.

## 8.9.9.1 build 2 - 22 December 2026
Based on the official v8.9.9.1.
- "Update Notepad++" in the ? menu checks version.txt in our downloads branch and offers the new installer through the web browser.
  It only checks when asked.
- Debug Info starts with "npp-exxos v8.9.9.1 build 2", and lists our two settings on their own lines.
- The official updater could still run if it had been set to check on exit, as the official code does not look at
  disableNppAutoUpdate.xml there. It no longer does.
- Read me: why this fork exists.

Tested under Wine set to Windows 7: the full build 1 run again (21 checks and the installer), and the update check against GitHub.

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
