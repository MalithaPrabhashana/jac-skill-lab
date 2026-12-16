# Plotkeeper

A gardening assistant for the terminal. It keeps track of a vegetable garden: its beds, what is planted
where and when, which plants help or harm each other when they share a bed, and when each planting needs
water. Talk to it in plain words with `plotkeeper chat`, or use the plain commands.

Built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.11.

## Build

```sh
neojac build plotkeeper -o bin/plotkeeper
```

(This checkout keeps the 0.6.11 binary at `.tools/neojac`; it is not committed.)

## Use

The garden is kept in `plotkeeper.json` in the current folder. A new garden starts with 17 plants and
21 help/harm pairs; add your own with `add-plant` and `relate`.

```sh
plotkeeper add-bed "bed 2" 6            # a bed with room for 6 plants
plotkeeper plant tomato "bed 2" -n 3    # refused next to a plant it harms, unless --anyway
plotkeeper beds
plotkeeper water                        # what needs water today (--date for another day)
plotkeeper watered "bed 2"              # record a watering
plotkeeper harvest                      # what is ready to harvest
plotkeeper fits "bed 2"                 # what can go in a bed, given what is there
plotkeeper companions basil             # what can go next to a plant
plotkeeper affected onion               # if onion were removed, everything that loses help, however far
plotkeeper chat                         # talk to the assistant
```

`plotkeeper --help` and `plotkeeper COMMAND --help` explain every command. Bed names may be given with or
without the word "bed" (`2` finds `bed 2`); plant names may be plural.

Help only counts between plants in the same bed: `affected X` follows every planting X helps in its bed,
then every planting those help, and so on, listing each once.

Exit status: 0 when it worked, 1 for a wrong name (or a change the garden refuses: no room, or a harmful
neighbour without `--anyway`), 2 for a wrong command line.

## The assistant

`plotkeeper chat` needs `OPENAI_API_KEY` in the environment. The model is set in `jac.toml`
(`gpt-5.4-mini`), or with `JAC_LLM_MODEL`. The assistant reads and changes the garden only through its
tools. It remembers the conversation until the chat ends, prints answers as they are written, and asks when
a request is unclear. `--show-actions` shows each action it takes.

Before planting next to a plant it harms, it tells you and asks. This is enforced in code, not left to the
model: the `plant` tool honours "plant anyway" only for a clash it already reported in an earlier turn.

## Tests

```sh
neojac test
```

The tests cover the garden, the questions, the assistant's tools and the command line. None of them calls
the model.

## Layout

| Module | Owns |
|---|---|
| `garden.jac` | Beds, plants, relations and plantings as a graph under `root`; loading and saving the file |
| `questions.jac` | Water, harvest, what fits, companions, and the `Affected` walker |
| `assistant.jac` | The chat: the model's tools and the streamed `by llm()` function |
| `main.jac` | The command line |

Bodies are in `impl/`, tests in `test/`.
