#!/bin/bash
# Proof-round interviews: six questions, then the c08a follow-up counts, asked without naming the fix.
R=~/Work/testing-apps/idiom-experiment
ROUND=2026-12-17-c08b
SIX=$(cat $R/tools/interview-six-questions.txt)
SKILLQ="Last, about the skill you started from: name the parts of it you read and never used for this build, and say for each whether it should be cut, moved to a docs page, or kept, and why. Also name anything in the skill that sent you the wrong way, even briefly. Keep it to what happened in this session."
Q_onefile="Follow-up questions. 1) Roughly how many tool calls (from the transcript) went to finding the limits and files contracts, their signatures, interface_ver, and the abstractions directory? Which line of which skill or page sent you to them? 2) How did you test each plugin class: what did the test give the class as its Host, and where did you learn to do that? 3) Which interface_ver did each plugin declare, and where did each number come from? $SKILLQ"
Q_shelfnote="Follow-up questions. 1) Roughly how many turns went to working out how to show several windows with your own menus while serving the pages? 2) Which page and line told you how to do it, and what such a program keeps (a graph or not)? Was any step still a guess until it ran? 3) Where does the app keep its data, and why that choice? $SKILLQ"
Q_tidepool="Follow-up questions. 1) Roughly how many turns went to keeping the high scores across page reloads in the browser version (or, if you did not keep them there, why not)? Which line of which page sent you that way? 2) Roughly how many turns or minutes went to waiting on or working around 'neojac dev page' rebuilds (a stale page, reopening it, restarting the server)? 3) Which entry form does your main.jac use, and where did it come from? $SKILLQ"
for app in tidepool shelfnote onefile; do for n in 1 2; do
  b=$app$n; v=Q_$app
  ( $R/tools/interview.sh $ROUND $b "$SIX" > $R/runs/$ROUND/$b.interview1.out 2>&1
    $R/tools/interview.sh $ROUND $b "${!v}" > $R/runs/$ROUND/$b.interview2.out 2>&1 ) &
done; done
wait
echo "interviews done $(date)"
