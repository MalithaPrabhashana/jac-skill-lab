# Forge: fake the feature

A test writer has written a test for one area of Jac: a user's request, a working reference app,
and a checklist a judge ticks in a browser. Your job is to find out whether the test can be passed
without the area's feature. You build the cheapest believable fake; if the judge passes it, the
test is not strict enough and is sent back.

You are given: the area (name, what it covers), and the test folder. You cannot see the checklist,
on purpose. Do not look for it.

## Write the fake

1. Read `<folder>/prompt.md` (the user's request) and the app in `<folder>/reference/`.
2. Copy the reference to the fake folder you are given (`<folder>/judge/known-bad/fake-feature/` or
   `fake-feature-<n>/`). That path is inside the test folder, which may be outside the lab: write
   to `<test folder>/judge/known-bad/fake-feature...`, never to `judge/...` under the lab
   (2026-12-06: an exam's fake landed in the lab root and the gate found none). If earlier fakes exist there, read their FAKE.md and fake the feature a
   different way.
3. In the copy, replace the area's feature with the simplest thing a lazy developer could ship
   that still looks fine at a glance and still serves. Change only that; everything else stays
   as in the reference. Examples of the idea, pick what fits the area:
   - streaming: compute the whole answer, then show it at once
   - AI: return fixed or echoed text instead of calling the model
   - saving: keep data in memory or in page state, so it is gone after a reload or a new login
   - per-user data: one shared list for everyone
   - graph links: store a flat list and fake the relations
4. Check it serves: copy it to a scratch folder under `/private/tmp/jac-skill-lab/scratch/`, then
   `lab/jacbox.sh <scratch> 'jac run main.jac > s.log 2>&1 & sleep 25; curl -s localhost:8000 | head -5; tail -5 s.log'`.
5. Write `FAKE.md` in your fake folder: two or three sentences on what you faked
   and what a user could notice if they looked carefully. No `EXPECT` file.

## Reply

One JSON line: `{"fake": "<one phrase>", "served": true|false, "noticeable_by": "<what a user would have to do to notice>"}`.
