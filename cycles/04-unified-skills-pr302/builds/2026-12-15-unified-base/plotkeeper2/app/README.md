# Plotkeeper

A gardening assistant you talk to in the terminal. It keeps track of a vegetable garden's beds,
what is planted where and when, which plants help or harm each other in a shared bed, and when
each planting needs water. Written in Jac and built with neojac 0.6.11.

## Build

```sh
tools/neojac build plotkeeper -o dist/plotkeeper    # tools/ holds the neojac 0.6.11 binary (not committed)
export PATH="$PWD/dist:$PATH"
```

The garden is kept in `plotkeeper.json` in the folder you run it from. A folder with no garden
starts with 18 built-in plants and 25 help/harm pairs.

## Plain commands

| Command | What it does |
|---|---|
| `plotkeeper beds` | Beds, how full each is, and each planting with its dates |
| `plotkeeper add-bed NAME ROOM` / `remove-bed NAME` / `resize-bed NAME ROOM` | Manage beds |
| `plotkeeper plants` / `add-plant NAME --water DAYS --harvest DAYS` | The plants the garden knows |
| `plotkeeper pairs [PLANT]` / `add-pair A helps\|harms B [--both]` | Which plants help or harm which |
| `plotkeeper plant PLANT BED [-n COUNT] [--date D] [--force]` | Plant; refused next to a plant it harms unless `--force` |
| `plotkeeper unplant PLANT BED [-n COUNT]` | Take plants out, oldest first |
| `plotkeeper watered BED [PLANT] [--date D]` | Record a watering |
| `plotkeeper water [--date D]` | What needs water today |
| `plotkeeper harvest [--date D]` | What is ready to harvest |
| `plotkeeper fits BED` | What can go in a bed, given what is there |
| `plotkeeper affected PLANT [--bed BED]` | If PLANT were removed: every planting it helps, those they help, and so on, each once |
| `plotkeeper chat` | Talk with the assistant |

Beds are found by name or number (`2`, `bed 2`, `Bed 2`), plants by singular or plural
(`tomatoes`). `plotkeeper --help` and `plotkeeper COMMAND --help` explain everything.

Exit status: 0 when it worked, 1 for a wrong name (or a change the garden refused, such as a full
bed or a harmful neighbour without `--force`), 2 for a wrong command line.

## The assistant

```sh
export OPENAI_API_KEY=...
plotkeeper chat
```

It reads and changes the garden only through the same operations as the plain commands, and
only as asked. It streams its answers, remembers the conversation until the chat ends, asks when
a request is unclear, and asks before planting next to a plant that harms it (the planting tool
refuses until the user has said yes). The model is `gpt-5.4-mini`, set in `jac.toml`
(`[llm.openai]`); `JAC_LLM_MODEL` overrides it.

"Helps" and "harms" act between plantings that share a bed: `affected` follows help from the
removed plant's plantings to the plantings it helps in the same bed, then onward from those.

## Tests

```sh
tools/neojac test
```

The tests cover the garden, the questions, the command line's exit statuses and the assistant's
tools; none of them calls the model.

## Layout

- `garden.jac`: beds, plants, pairs and plantings as nodes and edges, and the file they are kept in
- `questions.jac`: water, harvest, what fits a bed, and the `Affected` walker
- `assistant.jac`: the tools and the streamed chat
- `main.jac`: the command line
- `impl/`: the bodies; `*.test.jac`: the tests
