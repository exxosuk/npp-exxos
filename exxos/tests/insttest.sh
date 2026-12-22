#!/bin/bash
# insttest.sh - tests the npp-exxos installer under Wine: over an existing copy, while Notepad++ runs, clean install, uninstall. Run by hand; needs Xvfb :7.
cd /home/claude/npp; export DISPLAY=:7; P=$PWD/wp7; pgrep Xvfb >/dev/null || { setsid Xvfb :7 -screen 0 1280x800x24 >/dev/null 2>&1 & sleep 1; }
W(){ env -i HOME=/root USER=root PATH=/usr/bin:/bin DISPLAY=:7 LANG=C.UTF-8 LC_ALL=C.UTF-8 WINEDEBUG=-all WINEPREFIX=$P WINELOADER=${L:-/usr/lib/wine/wine64} ${L:-/usr/lib/wine/wine64} "$@"; }
[ -d $P ] || { W wineboot -i >/dev/null 2>&1; W winecfg -v win7 >/dev/null 2>&1; }
S=$(ls src/exxos/out/*setup*.exe); I="$P/drive_c/Program Files/Notepad++"; A=$P/drive_c/users/root/AppData/Roaming/Notepad++
echo "== over an existing install"; mkdir -p "$I/plugins/Demo"; echo old > "$I/notepad++.exe"; echo keep > "$I/uninstall.exe"; echo keep > "$I/plugins/Demo/Demo.txt"; W reg add 'HKLM\Software\Notepad++' /ve /d 'C:\Program Files\Notepad++' /f /reg:64 >/dev/null 2>&1
timeout 100 $(which wine || echo /usr/lib/wine/wine) --version >/dev/null 2>&1; R="env -i HOME=/root USER=root PATH=/usr/bin:/bin DISPLAY=:7 LANG=C.UTF-8 LC_ALL=C.UTF-8 WINEDEBUG=-all WINEPREFIX=$P"
timeout 100 $R wine "$S" /S 2>&1 | tail -2; echo "rc=$?"; ls "$I"; echo "uninstaller and plugin kept: $(cat "$I/uninstall.exe" "$I/plugins/Demo/Demo.txt" | tr '\n' ' ')"
$R wine reg query 'HKLM\Software\Microsoft\Windows\CurrentVersion\Uninstall\Notepad++' /reg:64 2>/dev/null | grep Display
echo "== runs from there"; (setsid $R wine 'C:\Program Files\Notepad++\notepad++.exe' >/dev/null 2>&1 &); sleep 12; N=$(xdotool search --onlyvisible --name 'Notepad\+\+' | tail -1); xdotool getwindowname $N; xdotool windowfocus $N; sleep .5; xdotool key F1; sleep 3; import -window root about.png
echo "== installer while it is running"; B=$(stat -c %Y "$I/notepad++.exe"); timeout 40 $R wine "$S" /S; echo "rc=$? (not 0 is right)"; pkill -f notepad; sleep 2; echo "settings in profile: $(ls "$A" | tr '\n' ' ')"
echo "== clean install"; rm -rf "$I"; $R wine reg delete 'HKLM\Software\Notepad++' /f /reg:64 >/dev/null 2>&1; timeout 100 $R wine "$S" /S; echo "files: $(ls "$I" | wc -l), uninstaller: $(ls "$I" | grep -c uninstall)"
echo "== uninstall"; timeout 60 $R wine "$I/uninstall.exe" /S; sleep 8; echo "left behind: $(ls "$I" 2>/dev/null | tr '\n' ' ')"; echo "settings still there: $(ls "$A" | wc -l) items"; ls "$P/drive_c/Program Files (x86)" | grep -i notepad
