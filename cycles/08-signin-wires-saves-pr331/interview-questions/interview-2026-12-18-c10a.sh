#!/bin/bash
# Round A interviews: the six questions, then follow-ups per app, then a struggle question.
R=~/Work/testing-apps/idiom-experiment
ROUND=${ROUND:-2026-12-18-c10a}
SIX=$(cat $R/tools/interview-six-questions.txt)
SKILLQ="Last, about the skill you started from: name the parts of it you read and never used for this build, and say for each whether it should be cut, moved to a docs page, or kept, and why. Also name anything in the skill that sent you the wrong way, even briefly. Keep it to what happened in this session."
HARD="Follow-up questions, from your own transcript. 1) Name the three places in this build that cost you the most tool calls, with a rough count for each, what you were trying to do, and what finally worked. 2) For each, which skill or docs line would have saved those calls, or what was missing. 3) Name every error code you hit more than once, and why it happened again."
Q_tripsplit="$HARD 4) How did you do sign-in and keep each person's trips apart (root per person, an auth plugin, your own table)? Where did you learn it? 5) How did you run the daily reminder (schedule, a job, a thread, a check on page load)? Where did you learn it? 6) How are amounts kept (cents as int, float, decimal) and why? $SKILLQ"
Q_tidepool="$HARD 4) Roughly how many tool calls went to keeping the high scores across page reloads, and to waiting on or working around 'neojac dev page' rebuilds? 5) Where are your tests, and did the test folder rule hold? $SKILLQ"
Q_onefile="$HARD 4) Roughly how many tool calls went to finding the limits and files contracts, their signatures and interface versions? Which line sent you to them? 5) How did you test each plugin class, and what did the test give it as its Host? $SKILLQ"
for b in "$@"; do app=$(echo $b | sed -E 's/h?[0-9]+$//'); v=Q_$app
  ( $R/tools/interview.sh $ROUND $b "$SIX" > $R/runs/$ROUND/$b.interview1.out 2>&1
    $R/tools/interview.sh $ROUND $b "${!v}" > $R/runs/$ROUND/$b.interview2.out 2>&1 ) &
done
wait
echo "interviews done $(date)"
