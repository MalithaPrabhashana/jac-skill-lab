# Plotkeeper

A gardening assistant for the terminal, written in Jac and built with neojac 0.6.11. It keeps
track of a vegetable garden: its beds, what is planted where and when, which plants help or harm
each other in a bed, and what needs water. You can talk to it (`plotkeeper chat`), or use plain
commands that do the same reads and changes without the AI.

## Build

```sh
.tools/neojac build plotkeeper -o dist/plotkeeper    # or: neojac run plotkeeper -- <args>
```

`.tools/neojac` is the neojac 0.6.11 release binary for macOS arm64. It is not committed:
download it from https://github.com/jaseci-labs/neojac/releases/tag/v0.6.11 again if it is missing.

## The garden

The garden lives in `./plotkeeper.json`, in the folder you run plotkeeper from. It is written
after every change. With no file yet you start with no beds and 18 known plants, joined by
24 built-in pairs (14 that help each other and 10 that harm each other). A pair works both ways.

```sh
plotkeeper add-bed "bed 1" 8          # a bed with room for 8 plants
plotkeeper plant tomato "bed 1" -n 3   # 3 tomatoes, planted today
plotkeeper plant potato "bed 1"        # refused: potato and tomato harm each other
plotkeeper plant potato "bed 1" --force
plotkeeper beds | plantings [--bed B] | plants | pairs [PLANT]
plotkeeper add-plant kale --water-every 3 --harvest-after 55
plotkeeper add-pair kale dill helps
plotkeeper remove 4                    # take planting #4 out
plotkeeper remove-bed "bed 1"
plotkeeper watered 1 2 | --bed "bed 1" | --all-due
```

Names are forgiving: `tomatoes` finds `tomato`, and `2` or `Bed 2` finds `bed 2`.

## Questions

```sh
plotkeeper water             # what needs water today
plotkeeper harvest           # what is ready to harvest
plotkeeper fits "bed 1"      # room left; good neighbours, neutral plants, plants to keep out
plotkeeper affected basil    # removing basil: what it helps, what those help, and so on
plotkeeper affected '#3'     # the same for one planting
```

A planting needs water once its plant's days between watering have passed since it was last
watered, or planted if it never was. It is ready to harvest once its days to harvest have passed
since it was planted. `affected` follows "helps" from planting to planting within each bed the
plant is in, and lists each planting once.

`PLOTKEEPER_TODAY=2026-06-01` makes plotkeeper take that day as today.

## The assistant

```sh
export OPENAI_API_KEY=...
plotkeeper chat
```

You can say things like "put three tomatoes in bed 2", "what can go next to the basil?" or "what
needs water today?". Answers are printed as they are written. The assistant remembers the
conversation until you say `bye` or press Ctrl-D. Its tools are the same actions the plain
commands use, so it can only do what the commands can. Before it plants something next to a
plant it harms, it tells you and asks first: the `plant` action refuses until it is called
with `confirmed`, which the assistant may only do after you say yes. If a request is unclear,
for example which bed, it asks.

It uses neojac's `openai` model plugin with `gpt-5.4-mini` (set in `jac.toml`). To use another
model for one run, set `JAC_LLM_MODEL`.

## Exit status

| Status | Meaning |
|---|---|
| 0 | It worked |
| 1 | A wrong name: no such bed, plant or planting |
| 2 | A wrong command line |
| 3 | Refused: no room, a harmful neighbour without `--force`, a name already taken, an unreadable garden file, or chat without `OPENAI_API_KEY` |

`plotkeeper --help` and `plotkeeper COMMAND --help` explain each command.

## Layout and tests

| Module | Owns |
|---|---|
| `garden.jac` | The graph: `Garden`, `Bed`, `Plant` and `Planting` nodes; `Holds`, `Of`, `Helps` and `Harms` edges; the JSON file |
| `questions.jac` | Water, harvest, what fits, and the `Affected` walker |
| `keeper.jac` | Every read and change, returned as text, for the commands and the assistant's tools |
| `assistant.jac` | `plotkeeper chat`: the model, its tools and the conversation |
| `main.jac` | The command line |

Function bodies live in `impl/`, and tests live in `<module>.test.jac`.

```sh
.tools/neojac test      # 36 tests; none call the AI
```
