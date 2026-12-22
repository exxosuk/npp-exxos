#!/bin/bash
# nxslow.sh - npp-exxos against a drive that needs 7 s to wake, and against a dead network PC with 3 open tabs. Run by hand; needs nxtest.sh's helpers.
source <(sed -n '/^cd /p;/^f(){/,/^text/p' nxtest.sh); pass=0;bad=0; D=wp5/dosdevices/x:
pkill -f notepad; for m in sd dd; do fusermount -u $m 2>/dev/null; mkdir -p $m; done; rm -f /tmp/asleep /tmp/dead
(setsid python3 slowdisk.py sd >/dev/null 2>&1 &); (setsid python3 deaddisk.py dd >/dev/null 2>&1 &); sleep 2
echo "== 7 local drive needs 7 s to wake"; rm -rf r; cp -r nx/app r; ln -sfn $PWD/sd $D; go 'X:\SLOW.TXT'; quit; rm -rf r/textcopies; touch /tmp/asleep; go; sleep 8; ok "opened from the real drive" "$(title)|$(text)" 'X:\SLOW.TXT|text from the slow drive'
echo "== 8 dead network PC, 3 tabs"; pkill -f notepad; sleep 1; ./we.sh reg add 'HKLM\Software\Wine\Drives' /v x: /d network /f >/dev/null 2>&1; pkill wineserver; sleep 2
rm -rf r; cp -r nx/app r; ln -sfn $PWD/dd $D; go 'X:\A.TXT' 'X:\B.TXT' 'X:\C.TXT'; sleep 2; quit; echo "  tabs in session: $(grep -c '<File' r/session.xml)"; touch /tmp/dead
s=$(date +%s); (setsid ./we.sh 'Z:\home\claude\npp\r\notepad++.exe' >/dev/null 2>&1 &); for i in $(seq 200); do case "$(title)" in *TXT*) break;; esac; sleep .5; done; e=$(( $(date +%s)-s )); echo "  start took $e s"; ok "title" "$(title | grep -c TXT)" 1; ok "under 12 s for 3 tabs" "$([ $e -lt 12 ] && echo yes)" yes; sleep 6; ok "text shown" "$(text)" "text from the slow drive"
rm -f /tmp/dead; pkill -f notepad; ./we.sh reg delete 'HKLM\Software\Wine\Drives' /v x: /f >/dev/null 2>&1; sleep 1; fusermount -u sd; fusermount -u dd; echo "RESULT pass=$pass fail=$bad"
