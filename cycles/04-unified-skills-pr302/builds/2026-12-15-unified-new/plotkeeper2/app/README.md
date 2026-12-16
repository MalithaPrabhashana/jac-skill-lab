# Plotkeeper

A gardening assistant for the terminal, written in Jac and built with neojac 0.6.11.
It keeps track of a vegetable garden's beds, plants, plantings, and which plants help
or harm each other. The garden is saved in `plotkeeper.json` in the current folder.

## Build, test, run

```sh
neojac build plotkeeper -o dist/plotkeeper   # the program
neojac test                                  # 32 tests; none call the AI
dist/plotkeeper --help                       # every command; COMMAND --help for one
```

(neojac 0.6.11 for macOS arm64 is kept at `.tools/neojac`, and git ignores it.)

## Plain commands

| Command | What it does |
|---|---|
| `beds` | list the beds and what is planted in each |
| `add-bed NAME ROOM`, `remove-bed NAME` | add a bed, or remove an empty one |
| `plants`, `add-plant NAME --water-every D --harvest-after D` | list or add kinds of plant |
| `pairs`, `relate A helps\|harms B` | list or add which plant helps or harms which |
| `plant PLANT BED [-n N] [--date D] [--yes]` | plant; refused next to a harmful plant unless `--yes` |
| `remove PLANT BED [-n N]` | take some or all of a plant out of a bed |
| `watered BED [PLANT] [--date D]` | record a watering |
| `water [--date D]` | what needs water today |
| `harvest [--date D]` | what is ready to harvest (and what is ready within a week) |
| `fits BED` | what can go in a bed, given what is there |
| `affected PLANT [--bed BED]` | what removing a plant affects, following each "helps" onward within the bed |
| `chat` | talk to the assistant |

Exit status: 0 when it worked, 1 for a wrong name (or a change the garden refuses),
2 for a wrong command line. Names are loose: `Tomatoes` finds `tomato`, and `2` finds `bed 2`.
`PLOTKEEPER_TODAY=YYYY-MM-DD` fixes "today", which helps with testing.

## The assistant

`plotkeeper chat` needs `OPENAI_API_KEY` in the environment. It uses `gpt-5.4-mini`
(set in `jac.toml`; `JAC_LLM_MODEL` overrides it). It reads and changes the garden only
through tools that wrap the commands above, and it streams its answers. It asks when a
request is unclear. If you ask it to plant something next to a plant it harms, it warns you
and waits for your yes; the code enforces this, so the model cannot skip asking.
