# Plotkeeper

A gardening assistant for the terminal, written in Jac for neojac 0.6.11. It keeps track of a
vegetable garden's beds, plants, plantings, and which plants help or harm each other. The garden
is kept in `plotkeeper.json` in the folder you run it in.

## Build, test, run

```sh
neojac build plotkeeper -o dist/plotkeeper
neojac test                      # no test calls the model
dist/plotkeeper --help
```

## Commands

| Command | Does |
|---|---|
| `beds`, `add-bed NAME ROOM`, `remove-bed NAME` | The beds |
| `plants`, `add-plant NAME --water-every D --harvest-after D` | The kinds of plant (18 built in) |
| `pairs [PLANT]`, `add-pair PLANT helps\|harms OTHER` | Which plants help or harm each other (23 pairs built in) |
| `plant PLANT BED [-n N] [--on DATE] [--force]` | Plant; refused next to a plant it harms unless `--force` |
| `unplant PLANT BED [-n N]` | Take plants out, latest first |
| `water`, `watered BED [PLANT]` | What needs water today; record a watering |
| `harvest` | What is ready to harvest |
| `fits BED` | What can go in a bed, given what is there |
| `affected PLANT [--bed BED]` | Every planting the plant helps, those they help, and so on |
| `chat` | Talk to the assistant |

`--today DATE` takes another date as today. Exit status: 0 when it worked, 1 for a wrong name,
2 for a wrong command line or a request the garden refuses.

## The assistant

`plotkeeper chat` needs `OPENAI_API_KEY`. The model is set in `jac.toml` (`[llm.openai] model`,
currently `gpt-5.4-mini`) or by `JAC_LLM_MODEL`.

```sh
OPENAI_API_KEY=... dist/plotkeeper chat
```
