#!/bin/bash
# ramdrive.sh - RAM drive case: file open and unedited, Notepad++ closed, drive is back but empty at the next start. Then the same with no edit a
# second time. Run by hand: ramdrive.sh <tree>. Needs we.sh, wp5, nx/app.
cd /home/claude/npp; export DISPLAY=:7; pgrep Xvfb >/dev/null || { rm -f /tmp/.X7-lock; setsid Xvfb :7 -screen 0 1280x800x24 >/dev/null 2>&1 & sleep 3; }
eval "$(sed -n '4,16p' nxtest.sh | grep -E '^(f|go|win|quit|away|back|title|text)\(\)')"
pkill -f 'r.notepad'; pkill -f 'notepad$'; sleep 1; rm -rf r net; cp -r nx/app r; cp $1/PowerEditor/gcc/bin.gcc.x86_64/notepad++.exe r/; mkdir net; printf 'ram drive text\r\n' > net/RAM.TXT; ln -sfn $PWD/net wp5/dosdevices/x:
go 'X:\RAM.TXT'; quit; rm net/RAM.TXT; go; echo "$1 | drive there but empty | box: $(xdotool getwindowname $(f 'Reload|Keep non|inaccessible|^Save') 2>/dev/null || echo none) | tab: $(title) | text: $(text)"
quit; go; echo "$1 | started once more | tab: $(title) | text: $(text)"; pkill -f 'r.notepad'; rm -f wp5/dosdevices/x:
