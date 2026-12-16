# Plotkeeper

A gardening assistant for the terminal. It keeps track of a vegetable garden: its beds, what is planted where and when, which plants help or harm each other, and when each planting needs water. It is written in Jac and built with neojac 0.6.11.

## Build, test, run

```sh
./tools/neojac build plotkeeper -o dist/plotkeeper    # tools/ holds neojac 0.6.11 (not committed)
./tools/neojac test                                   # 21 tests; none of them calls the AI
dist/plotkeeper --help
```

The garden is kept in `plotkeeper.json` in the current folder. On the first run it is seeded with 18 plants and 28 helps/harms pairs.

## Commands

| Command | What it does |
|---|---|
| `beds`, `add-bed NAME ROOM`, `remove-bed NAME` | The beds |
| `plants`, `add-plant NAME --water-every D --harvest-after D` | The plants |
| `pairs [PLANT]`, `add-pair A helps\|harms B`, `remove-pair A helps\|harms B` | Which plants help or harm each other |
| `plantings [BED]`, `plant PLANT BED [-n N] [--on DATE] [--anyway]`, `remove PLANT BED [-n N]`, `watered BED [PLANT]` | What is planted |
| `water`, `harvest` | What needs water today, and what is ready to harvest |
| `fits BED` | What can go in a bed, given what is already there |
| `companions PLANT` | What can go next to a plant |
| `affected PLANT [--bed BED]` | If PLANT were removed: every planting it helps, every planting those help, and so on, each listed once |
| `chat` | Talk to the assistant |

`--today DATE` (before or after the command) acts as if today were DATE. A bed is found by its name, or by a number `n` for a bed named `bed n`. Plant names may be plural.

Exit status: 0 when it worked, 1 for a wrong name or a change the garden refuses (a full bed, or a harmful neighbour without `--anyway`), 2 for a wrong command line.

## The assistant

`plotkeeper chat` needs `OPENAI_API_KEY` in the environment. It uses OpenAI's `gpt-5.4-mini`, set in `jac.toml` under `[llm.openai]` (or `JAC_LLM_MODEL` at run time). It reads and changes the garden only through the same functions the commands use. It asks when a request is unclear. Before planting next to a plant that harms or is harmed by one already there, it names the clash and waits for a yes. Answers stream as they are written. The chat remembers the conversation until you type `quit` or press Ctrl-D.

## Layout

| Module | Owns |
|---|---|
| `garden.jac` | Beds, plants, pairs and plantings as a graph under `root`, and the file they are kept in |
| `questions.jac` | Water, harvest, what fits, and the `Affected` walker |
| `views.jac` | The text the commands print and the tools return |
| `assistant.jac` | The chat: tools, rules and the streamed `by llm()` function |
| `main.jac` | The command line and exit statuses |

Bodies live in `impl/`, tests in `test/`, and the wiring between modules in `archwire.jac`.
