# Planboard: does it work

Draft 1. Run by a judge that has not seen the code, with commands only. Each item is pass or fail.
This checks behaviour. Idiom is scored separately from the source.

Scenario "launch": start Monday 2027-03-01, holiday 2027-03-05. People ana, ben, cal. Teams web (ana, ben),
ops (ben, cal). Items: design (task 3d, lead ana), build (task 5d, lead ben, helper ana), signoff
(approval, approver cal), deploy (task 1d, no lead), docs (task 2d, lead cal), live (milestone).
Waits: build <- design; signoff <- build; deploy <- signoff (gap 1, "change window"); docs <- design;
live <- deploy, docs.

1. `init`, adding the people, teams and six items all exit 0, and `list` shows six items with their kinds.
2. An approval given an estimate, or a milestone given a person, is refused with exit 1.
3. Marking `live` done by hand is refused.
4. `show build` lists that it waits for design, that signoff waits for it, lead ben and helper ana.
5. `show deploy` shows the gap of 1 day and the reason "change window" on its wait.
6. Showing person ben lists teams web and ops and the open item build as lead.
7. Showing team web lists ana leading 1 open item and ben leading 1.
8. A second lead on build is refused.
9. `blocked-by live` lists deploy and docs at 1 step, signoff and design at 2, build at 3, and nothing twice.
10. `impact design` lists build, docs, signoff, deploy and live, each once.
11. `ready` lists only design at the start; after design is done it lists build and docs.
12. `unowned live` names deploy, and only deploy.
13. `schedule` gives design 03-01 to 03-03, build 03-04 to 03-11 (skipping the holiday and the weekend),
    signoff 03-12, deploy 03-16, docs 03-04 to 03-08, and a project finish of 2027-03-16.
14. `schedule` marks design, build, signoff, deploy and live as the longest chain, and not docs.
15. `schedule --if build+2` moves the project finish by 2 working days.
16. Marking design, build, signoff, deploy and docs done makes `live` show as done without marking it.
17. Making design wait for live is refused, the message names the loop, and the plan file is unchanged.
18. A plan file edited by hand to hold that loop: `check` reports it and exits 1; `blocked-by`, `impact`
    and `schedule` each return within 5 seconds without crashing.
19. `check` on a hand-edited file reports an approval with no approver and a wait on a name that does not exist.
20. A wrong command line exits 2; an unknown item name exits 1; `--help` works for the program and for one command.
21. `neojac test` passes and runs at least one test for a chain question, one for the schedule and one for a loop.

The dates in items 13 and 15 were checked with a separate calculation on 2026-12-12. They read a gap
of 1 as one full working day between the two items (signoff ends Friday 03-12, Monday 03-15 is the
gap, deploy runs Tuesday 03-16). A build that reads the gap differently may be off by one day; the
judge should accept that if the build is consistent.
