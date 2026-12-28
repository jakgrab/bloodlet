#!/bin/zsh
# Frame times of the prototype and the demo in their real windows, in turn, on the current power
# settings. Each run plays the same 27 seconds: idle, hover, partly filled, cleaning.
#
#   tools/measure.sh PROTOTYPE_DIR OUT_DIR [RUNS]
#
# PROTOTYPE_DIR holds the built prototype, `organs`. Leave the Mac alone while it runs: a window
# that is covered stops drawing. A run that lost sight of its window is named at the end.
set -e
proto=${1:a}; out=${2:a}; runs=${3:-5}
cd ${0:A:h}/..
mkdir -p $out
blood build bloodlet.gore.demo.main -o $out/demo --release
clang -dynamiclib -fobjc-arc -Wno-deprecated-declarations -framework AppKit -framework Metal -framework QuartzCore tools/frame_probe.m -o $out/probe.dylib

start='0.8 move 640 700; 2 mark idle; 6 mark -; 6.1 move 306 196; 7.5 mark hover; 11 mark -; 11.1 click 306 196; 13 click 306 335'
finish='15.2 move 640 700; 17.5 mark partial; 21 mark -; 21.8 click 1140 758; 22 move 640 700; 22.2 mark cleaning; 26.6 mark -; 27 quit'
# The prototype fills part of an organ in a panel, and asks before it cleans.
panel='14.5 click 1000 268; 15 click 1109 394; 21.1 click 1140 758'

pmset -g | grep lowpowermode; pmset -g batt | head -1
caffeinate -u -t 2; caffeinate -d -w $$ &
for i in {1..$runs}; do
    (cd $proto; PROBE_OUT=$out/prototype-$i.csv PROBE_SCRIPT="$start; $panel; $finish" DYLD_INSERT_LIBRARIES=$out/probe.dylib ./organs 2>/dev/null)
    PROBE_OUT=$out/demo-$i.csv PROBE_SCRIPT="$start; $finish" DYLD_INSERT_LIBRARIES=$out/probe.dylib $out/demo 2>/dev/null
done
pmset -g | grep lowpowermode; pmset -g batt | head -1
python3 tools/frames.py $out/prototype-*.csv $out/demo-*.csv
! grep -l '^sight,,[^,]*,0' $out/*.csv
