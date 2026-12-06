# Forge: review a test

A test writer wrote a test for one area of Jac, and it passed the mechanical gate: the judge passed
the reference app, caught each broken app, and caught an independent agent's fake of the feature.
You are a second pair of eyes for what that gate cannot see. Read only: do not edit, run anything
that costs money, or fix the test yourself.

How the test is used: a student agent gets `prompt.md` and builds a Jac web app. A judge agent then
uses the running app through `jac browse` (one browser command per shell call, each taking 1 to 3
seconds; see `lab/judge.sh`) and marks each checklist item pass or fail without seeing code. AI
replies come from a real model through a local proxy, a few seconds per reply. A skill for the area
is scored on the items in `judge/area_items` only; the other items guard against breaking things.

Read all of: `prompt.md`, `judge/checklist.md`, `judge/area_items`, `reference/`, and every
`judge/known-bad/*/` (`EXPECT` is the item it must fail; `fake-feature/FAKE.md` describes the
independent fake).

The `fake-feature*` folders are the adversary's fakes. They have no `EXPECT` on purpose: a fake only
has to fail at least one area item, whichever. Unless you are given "Uncaught fakes" below, the gate
already saw the judge fail every fake on at least one area item, so do not report a fake as
uncaught or ask for an `EXPECT` for it (2026-12-06: a sound accounts test was sent back for that).
If the prompt gives the gate's result lines, they say which items caught each fake.

Answer, each with file and line as evidence:

1. Does the reference build the area's feature the way a normal developer would? Look for anything
   that makes it easier to judge than a normal app (artificial delays, extra labels, test-only
   pages, fixed data). A reference that fakes the feature makes the whole test wrong.
2. Could a correctly built app, written another normal way, fail an area item for reasons that are
   not its fault (timing, wording the prompt does not fix, layout, the judge's step speed)?
3. Could an app without the feature pass an area item?
4. Are the area items the right ones, and are the other items fair?
4b. Could an area item pass because an earlier step never happened (something "is no longer
   shown" when it was never shown)? Each such item needs a line in `judge/depends`. Do not send
   the test back for this alone: give the lines yourself in `"depends"` (item -> items it needs),
   and if nothing else is wrong the verdict is "usable". The forge adds them to `judge/depends`;
   they only change scoring and can only make passing harder (2026-12-06: a good endpoints test
   was thrown away over two missing lines).

4c. Only if you are given capabilities to test: does each area item test one of them, in this app?
   They are the first practice test's area items, and the skill is tuned on that test, so an area
   item about another part of the area measures something the skill was never tuned for
   (2026-12-06). Each such item is a change.
5. Only if you are given uncaught fakes: the judge passed these fakes on most area items. For each,
   read its `FAKE.md` and code: could an ordinary user, using only the app's links and buttons
   (no typing addresses, no developer tools), ever notice the feature is missing? If yes, the
   checklist should have caught it (`"visible": true`, and say which item to add). If no, it is a
   blind spot of browser testing (`"visible": false`), recorded with the test.
   "Visible" means visible to the judge, not only to a fast human: the judge takes 1 to 3 seconds per
   browser step, so anything that shows only inside a shorter window (a save delayed by a second or
   two, a stream versus a fast typewriter) cannot be caught by any checklist item. Mark those
   `"visible": false` and say "faster than the judge" in `why` (2026-12-06: a good journal test was
   dropped over a 1.5 s delayed save).

Reply with one JSON line, nothing else:
`{"verdict": "usable" | "changes" | "not usable", "problems": ["one sentence each, with file:line"], "changes": ["what the writer must change"], "fakes": [{"name": "fake-feature-2", "visible": false, "why": "one sentence"}], "depends": {"7": [4, 6]}}`
(`fakes` only when you were given uncaught fakes.)
