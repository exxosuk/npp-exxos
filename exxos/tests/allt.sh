#!/bin/bash
# allt.sh - full test run: nxtest, nxslow, insttest. Run by hand. Writes nxtest2.log, nxslow2.log, insttest2.log.
cd /home/claude/npp
./nxtest.sh > nxtest2.log 2>&1; bash nxslow.sh > nxslow2.log 2>&1; bash insttest.sh > insttest2.log 2>&1
