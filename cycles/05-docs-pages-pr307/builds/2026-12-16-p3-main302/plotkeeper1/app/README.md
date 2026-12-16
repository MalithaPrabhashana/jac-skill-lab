# Plotkeeper

A gardening assistant for the terminal, written in Jac and built with neojac 0.6.11. It keeps track of a
vegetable garden's beds, what is planted where and when, which plants help or harm each other, and
when each planting needs water. You can talk to it, or use the plain commands.

The garden is kept in `plotkeeper.json` in the current folder. A folder with no garden starts with
the built-in plants (18) and pairs (14 that help, 10 that harm).

## Build, test, run

```sh
neojac build plotkeeper -o plotkeeper
neojac test
./plotkeeper --help
```

## Commands

| Command | Does |
|---|---|
| `beds`, `add-bed NAME ROOM`, `remove-bed NAME` | List, add and remove beds |
| `plants`, `add-plant NAME WATER_DAYS HARVEST_DAYS` | List and add plants |
| `pairs [PLANT]`, `add-pair A helps\|harms B` | List and add the plants that help or harm each other |
| `plant BED PLANT [COUNT] [--on DATE] [--force]` | Plant. Refused next to a plant it harms, unless `--force` |
| `plantings [BED]`, `unplant NUMBER` | List plantings by number, and remove one |
| `watered NUMBER... \| --bed BED \| --all [--on DATE]` | Record a watering |
| `water`, `harvest` | What needs water today, what is ready to harvest |
| `fits BED` | What can go in a bed, given what is already there |
| `affected PLANT\|NUMBER [--bed BED]` | Every planting the plant helps, every planting those help, and so on |
| `chat` | Talk with the assistant |

`--today DATE` acts as if today were DATE. Exit status: 0 when it worked, 1 for a wrong name or a refused
change, 2 for a wrong command line.

## The assistant

`plotkeeper chat` needs `OPENAI_API_KEY` in the environment. The model is set in `jac.toml`
(`gpt-5.4-mini`), or with `JAC_LLM_MODEL`. The assistant reads and changes the garden only through
its tools. Each change is saved as soon as it is made. Before planting next to a plant it harms, it asks
first: the planting tool refuses unless it is passed `confirmed=true`. The chat ends with `bye` or Ctrl-D.
