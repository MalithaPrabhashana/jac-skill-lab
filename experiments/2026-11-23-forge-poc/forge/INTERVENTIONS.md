# Human interventions

1. 2026-11-23 14:00-14:25, infrastructure, not judgment. The judge's Postgres fix from 11-22 did not
   work (jac takes its cache folder from the account's home, not $HOME, and a build in the judge
   container leaves its Postgres running). The disk then filled and damaged Docker's storage.
   Done by hand: freed 5 GB of old run folders, restarted colima, moved the judge's build check to
   its own container (served 3 of 3 after), stopped the forge, and reset the two areas whose tests
   failed only because an app could not start (sharing attempt 2: a broken app, so it looked uncaught; styling attempt 1: the working app). Old gate
   results kept as gates/*-infra.json so their cost still counts. Sharing attempt 1 was a real
   failure (reference 9/10) and is redone with the rest.

2. 2026-11-23 14:55-15:15, infrastructure. The disk-full moment had damaged colima's data disk
   (ext4 journal aborted, image blobs unreadable), so styling's reference "did not start" again.
   Done by hand, with the owner's OK: paused and stopped the forge, ran e2fsck on the colima data
   disk, removed and rebuilt the student image, checked it (served 3 of 3), reset styling again.

3. 2026-11-23 15:26-15:55, infrastructure. New I/O errors at 15:26 on both colima disks (root and
   data) broke the dashboard and styling's reference again. With the owner's OK: stopped the forge,
   deleted colima including its data disk (`colima delete --data`; plain delete keeps it), new VM
   with a 60 GB disk, rebuilt the student image from scratch, reset styling. Both disks failing at
   once points at the host volume briefly filling, not the disk image; a free-space logger now runs
   (/private/tmp/jac-skill-lab/diskfree.log).

4. 2026-11-23 ~19:50-20:06, power loss. The Mac was powered off during "Write the skill" (tuner for
   streaming running since 19:24, no skill file written yet). Restarted colima, proxy and dashboard
   and resumed the forge; finished steps were kept, the tuner starts again.

5. 2026-11-23 20:58, engine bug. The sealed final exam lived in /tmp, which macOS empties on restart,
   so the power-off deleted it and "Final exam" crashed. Fixed lab/forge.py to keep sealed exams in
   ~/.jac-skill-lab-sealed/<exp>; reset the exam step (tuning results kept) so a new hidden exam is
   written. The lost exam's gate cost is kept as gates/*-lost.json.
