# Plotkeeper

A gardening assistant you talk to in the terminal. It keeps track of a vegetable garden: its beds,
what is planted where and when, which plants help or harm each other when they share a bed, and
when each planting needs water. Built with neojac 0.6.11.

## Build and test

```sh
neojac build plotkeeper -o plotkeeper   # the program
neojac test                             # 30 tests; none of them calls the model
```

## Use

The garden is kept in `plotkeeper.json` in the current folder. A new garden starts with 19 plants
and 24 helps/harms pairs.

```sh
plotkeeper add-bed "bed 2" 8
plotkeeper plant "bed 2" tomatoes 3
plotkeeper plant "bed 2" fennel          # refused: fennel harms tomato (add --anyway)
plotkeeper water                         # what needs water today
plotkeeper watered "bed 2"               # record a watering
plotkeeper harvest                       # what is ready to harvest
plotkeeper suggest "bed 2"               # what can go in the bed
plotkeeper affected basil                # what removing basil affects
plotkeeper --help                        # every command; plotkeeper COMMAND --help for one
```

`--today YYYY-MM-DD` before the command treats that date as today.

Exit status: 0 when the command worked, 1 when a name is wrong or the garden refuses the change
(a full bed, a clash), 2 when the command line is wrong.

## Chat

```sh
OPENAI_API_KEY=... plotkeeper chat
```

The assistant reads and changes the garden only through the same actions the commands use, and
saves after each change. It asks when a request is unclear, and plants next to a plant it harms
only after telling you and hearing yes. It remembers the conversation until you type `quit` (or
press Ctrl-D). The model is `gpt-5.4-mini` on the `openai` plugin, set in `jac.toml`;
`JAC_LLM_MODEL` overrides it.

## Layout

| Module | Holds |
|---|---|
| `garden.jac` | Plants, beds, plantings and pairs as nodes and edges; the file; every change |
| `questions.jac` | Water, harvest, what fits, and the walker for what a removal affects |
| `assistant.jac` | The tools the model is given, and the chat loop |
| `main.jac` | The command line |

Bodies are in `impl/`, tests in `*.test.jac` beside each module, and the wiring in `archwire.jac`.
