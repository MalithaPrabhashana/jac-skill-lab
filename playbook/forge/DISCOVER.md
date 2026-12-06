# Forge: discover areas

You map Jac into areas and pick the ones worth probing. You write one file and run no students.

## Read

- The descriptions of jac's own skills: `head -6 baselines/jac-<JAC_VERSION>/skills/*/SKILL.md`.
  Each one is a part of Jac. Open a full SKILL.md only when its description is unclear.
- The current package (what we already tuned): the folders listed in the arm file you are given,
  `head -6 <each>/SKILL.md`.
- `bin/jac-<JAC_VERSION>-<platform> --help` for the command-line side.

## Decide

1. Group jac's skills into 10 to 20 areas a user would recognise ("walk a graph to compute
   something", "stream a model's answer to the page", "share data between users"). Merge skills that
   serve one user need; leave out areas only for other platforms (desktop, mobile, native, wasm,
   packaging, deployment infrastructure).
   An area is one capability: something a user notices working or missing in one way. If a group
   covers unrelated things (timers that tick on their own, data kept in the browser, keyboard
   shortcuts), split it. A skill is tuned on one test of the area and judged on another, so a broad
   area lets the two tests check different things (2026-12-06, "js-interop": timers vs drafts).
2. For each area: which package skill already covers it (or none), and whether a working result can
   be seen by a person using a web app in a browser (`web_visible`). The probe can only grade areas
   that are web visible. An area whose working result shows *only* as timing (an answer arriving
   bit by bit, something being faster) is `web_visible: false` with `"needs_env": "why"`: a judge
   taking a browser step every few seconds cannot tell a real stream from a typewriter effect
   unless the lab slows the model down during judging (2026-12-04).
3. Pick the probe set: the number of areas you are told, all `web_visible`, preferring areas no
   package skill covers, then areas users ask for most often.

## Write

`<out_dir>/areas.json`, exactly this shape:

```json
{"areas": [{"id": "walkers", "name": "Walk a graph to compute something", "jac_skills": ["jac-walker-patterns"],
            "covered_by": ["jac-graph"], "web_visible": true,
            "example_request": "a sentence a user would type that needs this area"}],
 "probe": ["walkers", "..."],
 "why": {"walkers": "one sentence on why it is in the probe set"}}
```

`id` is lower case letters and dashes, at most 16 characters. Reply with one line: how many areas
and which ids you picked.
