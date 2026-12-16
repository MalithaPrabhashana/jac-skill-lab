# Plotkeeper

A gardening assistant you talk to in the terminal. It tracks a vegetable garden's beds, what is planted where and when, which plants help or harm each other, and when each planting needs water. Built with neojac 0.6.11.

## Build and test

```sh
neojac build plotkeeper -o dist/plotkeeper    # the program
neojac test                                   # 34 tests; none of them calls the AI
```

## The garden

The garden is kept in `plotkeeper.json` in the folder you run Plotkeeper in. A garden with no file yet starts with 18 plants and 25 built-in pairs (`plotkeeper pairs` lists them) and no beds. Reading commands do not create the file; the first change does.

- A **bed** has a name and room for a number of plants. Beds are matched ignoring case and spacing, and `2` finds `bed 2`.
- A **plant** has its days between watering and its days to harvest. Plurals work: `tomatoes` finds `tomato`.
- A **pair** says one plant helps or harms another when they share a bed.
- A **planting** is a plant in a bed: how many, the day it was planted, and the day it was last watered (planting day counts as watering day).

## Commands

| Command | What it does |
|---|---|
| `beds`, `bed NAME` | Beds, how full they are, and their plantings |
| `add-bed NAME SIZE`, `resize-bed NAME SIZE`, `remove-bed NAME` | Change beds |
| `plants`, `add-plant NAME WATER_DAYS HARVEST_DAYS` | Plants |
| `pairs [PLANT]`, `add-pair PLANT helps\|harms OTHER` | Good and bad neighbours |
| `plant BED PLANT [COUNT] [--on DATE] [--anyway]` | Plant something. If a plant already in the bed harms it, or it harms one, this is refused unless you add `--anyway` |
| `unplant BED PLANT [COUNT]` | Take plants out, latest first; all of that plant if you give no number |
| `water [--today DATE]` | What needs water today |
| `watered BED [PLANT] [--on DATE]` | Record a watering |
| `harvest [--today DATE]` | What is ready to harvest |
| `fits BED` | What can go in a bed given what is there: helpers first, then the plants to keep out and why |
| `affected PLANT [--bed BED]` | If PLANT were removed: every planting it helps, every planting those help, and so on, each listed once. Help only counts between plantings in the same bed |
| `chat [--today DATE]` | Talk to the assistant |

`plotkeeper --help` and `plotkeeper COMMAND --help` describe each command. Exit status is 0 when the command worked, 1 for a wrong name (or a change the garden refuses, such as no room left or a harmful neighbour without `--anyway`), and 2 for a wrong command line.

## The assistant

```sh
OPENAI_API_KEY=... dist/plotkeeper chat
```

The assistant reads and changes the garden through the same functions the commands use. It prints its answer as it is written and remembers the conversation until you type `quit` or press Ctrl-D. It changes only what you ask it to change. When a request is unclear (which bed? how many?) it asks first. The planting tool will not plant next to a harmful neighbour until it is called again with `go_ahead`, and the assistant's rules allow that only after you say yes to the warning.

The model is `gpt-5.4-mini`, set under `[llm.openai]` in `jac.toml`. You can override it with `JAC_LLM_MODEL`.
