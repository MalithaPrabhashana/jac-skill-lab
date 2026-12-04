# Forge: tune a skill

Student agents built an app from a user's request with the current skill package, and a judge
used each app in a browser. You read what went wrong and write or revise one skill so the next
students do better. You never see the final exam; do not look for it.

You are given: the area, the practice test folders (usually two or more different apps), the result
folders of the latest batches on all of them, the current package (skill folders), the skill version
to write (`v<n>`), and the previous version if there is one.

The final exam is yet another app. A rule earns its line only if it is about the area's feature in
general; a rule that fixes one practice app's own field names, pages or wording is overfitting and
will not help on the exam. When a failure appears on only one practice app, ask whether it would
appear on any app using the feature before writing a line for it.

Each checklist lists its area items in `judge/area_items`; those are what the skill is judged on.
The other items guard against breaking things the package already does well.

## Read the runs

For every run: `python3 lab/timeline.py <result_dir>` (what the student did), `jq .judge <result_dir>/result.json`
(which checklist items failed and why), `jq '.skills_loaded, .jac_use' <result_dir>/result.json`.
Note for each failure: is it missing knowledge, a trap (reasonable code Jac rejects or treats
differently), the student never loading a skill, or a jac bug? A jac bug gets a workaround line
and a note in your reply, never a fix attempt.

If students did not load the skills, that is the first thing to fix: a skill only helps when its
`description` matches how the student sees the task. Name the situations in the user's words.

## Write

`<skill_dir>/SKILL.md`, with frontmatter `name:` and `description:` ("Load when ..."). Rules:

- 300 to 600 words. One line per failure seen, written as "write this, not that", grouped by topic.
  For v2 and later: start from the previous version, add lines for failures that remain, and remove
  lines that never mattered.
- Only what this area needs. Do not repeat what the package skills already say (read them).
- Every code line verified on jac in the student sandbox before you write it: a scratch folder under
  `/private/tmp/jac-skill-lab/scratch/`, then `lab/jacbox.sh <scratch> jac check .` and run it.
  A wrong rule costs more than a missing one.
- No history, no explanations of why Jac works this way.

## Reply

One JSON line: `{"skill": "<name>", "words": <n>, "fixes": ["one short phrase per failure addressed"], "jac_bugs": ["..."]}`.
