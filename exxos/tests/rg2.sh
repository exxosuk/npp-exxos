#!/bin/bash
# rg2.sh - case G only: the kept tab is not in front at the next start. The session file is set to have the other tab in front. Run by hand.
cd /home/claude/npp; bash /tmp/clean.sh; sed '/^echo "== A/,$d' rtest.sh > /tmp/rlib.sh; set -- src; . /tmp/rlib.sh
keep; pkill -f 'notepad$'; sleep 1; quit; printf 'NEWER text\r\n' > kt/KEEP.TXT; cp r/session.xml /tmp/s0.xml
python3 - <<'P'
import re
t=open('r/session.xml',encoding='utf-8').read(); m=re.search(r'<File [^>]*KEEP\.TXT[^>]*?(/>|>.*?</File>)',t,re.S); e=m.group(0)
n=re.sub(r'backupFilePath="[^"]*"','backupFilePath=""',e).replace('KEEP.TXT','TWO.TXT')
t=t.replace(e,e+n); t=re.sub(r'(<mainView activeIndex=")\d+','\\g<1>1',t); open('r/session.xml','w',encoding='utf-8').write(t)
P
go; ok "asks at start" "$([ -n "$(f Reload)" ] && echo yes)" yes; sleep 9; ok "backup still there" "$(ls r/backup | wc -l)" 1; box n; sleep 4; import -window root rg2_a.png; echo "  title: $(title) | text: $(text)"
xdotool mousemove 45 89 click 1; sleep 2; import -window root rg2_b.png; ok "kept tab" "$(title)|$(text)" "*$P|old text"; xdotool mousemove 160 89 click 1; sleep 2; ok "other tab" "$(title)|$(text)" 'Z:\home\claude\npp\kt\TWO.TXT|second file'
quit; ok "both in the session" "$(grep -o "<File " r/session.xml | wc -l)" 2; go; box n; sleep 3; xdotool mousemove 45 89 click 1; sleep 2; ok "kept tab after another start" "$(title)|$(text)" "*$P|old text"; ok "files untouched" "$(disk)|$(tr -d '\r' < kt/TWO.TXT)" 'NEWER text|second file'
echo "RESULT pass=$pass fail=$bad"; pkill -f 'r.notepad'
