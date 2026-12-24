npp-exxos - an unofficial fork of Notepad++
===========================================

This is not the official Notepad++ and is not supported by the Notepad++ team. Please do not report problems with it to them.
Official version: https://notepad-plus-plus.org
This fork:        https://github.com/exxosuk/npp-exxos

Windows version
---------------
Made for Windows 7 (64-bit). No later version of Windows has been tested.

What is different
-----------------
1. Sleeping drives. Notepad++ gave up on a file after 3 seconds at start-up, so files on a hard drive that has to spin up were dropped.
   Local and removable drives now get 30 seconds. Network drives keep the original 3 seconds, and a dead network PC is only waited
   for once, not once for every file on it.
2. Missing drives. The text of every open tab is kept, not only edited ones. If the drive is missing at the next start (floppy, USB
   stick, network PC that is switched off), the tab still opens with its text and can be edited. When the drive comes back, the tab
   carries on as normal. If the file was changed meanwhile and the tab was not, the new version is loaded.
3. "Keep this file in editor". Answering Yes now makes a backup straight away. Before, the text was lost at the next start unless
   it had been edited.
   If that file comes back with different text in it, you are asked whether to reload it or keep what you have.
4. Empty floppy drive. Windows no longer shows its "There is no disk in the drive" box over Notepad++.

Settings
--------
Settings > Preferences > Backup:
- Keep the text of all open tabs, for when a drive is missing (on by default)
- Wait for a sleeping drive for up to N seconds (3 to 120, 30 by default)

Good to know
------------
- The kept text is stored in %APPDATA%\Notepad++\textcopies. Files over 20 MB are left out. Copies of closed files are deleted at
  the next start. Turn the option off if you do not want files from other machines copied to this one.
- "Remember current session for next launch" must be on.
- The official automatic updater is switched off, as it would replace this version. "Update Notepad++" in the ? menu checks
  our own page on GitHub and offers the new installer if there is one. It only checks when you ask it to.
- 64-bit only. The files are not signed, so Windows may warn about them.
- To go back, run the official Notepad++ installer. Settings are shared and stay as they are.

Licence: GPL v3, the same as Notepad++. The full source is on GitHub.
