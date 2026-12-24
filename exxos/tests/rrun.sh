#!/bin/bash
# rrun.sh - rtest.sh on ours from a clean state. Run by hand. Writes rtest.log.
cd /home/claude/npp; bash /tmp/clean.sh; bash rtest.sh src > rtest.log 2>&1
