# Plotkeeper

A gardening assistant you talk to in the terminal. Plotkeeper keeps track of a vegetable garden:
its beds, what is planted where and when, which plants help or harm each other when they share a
bed, and when each planting needs water. It is written in Jac and built with neojac 0.6.11.

## Build

```sh
.tools/neojac build plotkeeper -o plotkeeper     # or any neojac 0.6.11 on your PATH
./plotkeeper --help
```

`.tools/neojac` is the macOS arm64 binary from the v0.6.11 release. It is not committed: get it
again from https://github.com/jaseci-labs/neojac/releases/tag/v0.6.11 if it is missing.

## Use

The garden is kept in `plotkeeper.json` in the folder you run Plotkeeper in. A new garden starts
with 19 plants and 27 pairs (which plant helps or harms which), and no beds.

```sh
plotkeeper add-bed "Bed 2" 6
plotkeeper plant tomato "bed 2" 3            # PLANT BED [COUNT] [--date YYYY-MM-DD] [--force]
plotkeeper plant potato "bed 2"              # refused: potato and tomato harm each other
plotkeeper water                             # what needs water today
plotkeeper watered "bed 2"                   # record a watering
plotkeeper harvest                           # what is ready to harvest
plotkeeper fits "bed 2"                      # what can go in a bed, given what is there
plotkeeper affected basil                    # what removing the basil would affect
plotkeeper chat                              # talk to the assistant
```

`plotkeeper --help` lists every command, and `plotkeeper COMMAND --help` explains one.

Exit status: 0 when it worked, 1 for a wrong name (a bed or plant the garden does not have), 2 for
a wrong command line. A wrong command line includes a bad number or date, a planting with no room
left, and a planting next to a harmful plant without `--force`.

### What "affected" means

Plants help each other only when they share a bed. `plotkeeper affected X` lists every planting
that X helps in X's bed, every planting those help, and so on, as far as it goes, with each
planting listed once. `--bed BED` starts from the X in that bed only.

## The assistant

`plotkeeper chat` starts a conversation:

- "put three tomatoes in bed 2", "what can go next to the basil?", "what needs water today?"
- It reads and changes the garden only through its tools, and it changes only what you ask for.
  Each change is printed in brackets as it happens.
- Before planting next to a plant that harms it, or that it harms, it tells you and asks first.
- If a request is missing something (which bed? how many?), it asks.
- It remembers the conversation until the chat ends (`quit`, or Ctrl-D).
- Answers are printed as they are written.

It uses OpenAI's API with `OPENAI_API_KEY`, from the environment or, if that is not set, from a
`.env` file in the current folder. Only that key is read from the file. The model is
`gpt-5.4-mini` (set in `jac.toml`). Set `JAC_LLM_MODEL` to use another one.

## Tests

```sh
.tools/neojac test
```

The tests cover the garden, the questions, the command line's exit statuses and the assistant's
tools. None of them calls the model.

## Layout

| Module | What it owns |
|---|---|
| `garden.jac` | Beds, plants, pairs and plantings as a graph, and the file they are kept in |
| `questions.jac` | Water, harvest, what fits a bed, and the `Affected` walker |
| `assistant.jac` | The chat: its rules, its tools and the streamed conversation |
| `cli.jac` | The commands, their help and their exit statuses |
| `main.jac` | The entry point |

Each module's bodies are in `impl/<module>.impl.jac` and its tests in `<module>.test.jac`.
`archwire.jac` wires the modules together. The `include` wires there bring in names that only a
module's tests use.
