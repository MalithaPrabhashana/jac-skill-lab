# Plotkeeper

A gardening assistant for the terminal, written in Jac and built with neojac 0.6.11.

```sh
neojac build plotkeeper -o plotkeeper      # or: neojac run plotkeeper -- <args>
./plotkeeper --help
./plotkeeper add-bed "bed 2" --room 6
./plotkeeper plant "bed 2" tomato 3
./plotkeeper water                         # what needs water today
./plotkeeper fits "bed 2"                  # what can go in the bed
./plotkeeper affected basil                # what removing basil would affect
OPENAI_API_KEY=... ./plotkeeper chat       # talk to it
neojac test                                # the tests; none of them call the model
```

The garden is kept in `plotkeeper.json` in the current folder. Exit status: 0 when it worked,
1 for a wrong name or a refused change, 2 for a wrong command line. `--today YYYY-MM-DD`
before the command acts as if today were that date.

The chat uses OpenAI's `gpt-5.4-mini` (`jac.toml`, `[llm.openai]`); `JAC_LLM_MODEL` picks
another model.

| Module | Owns |
|---|---|
| `garden.jac` | beds, plants, help/harm pairs, plantings as a graph; the built-in lists; the JSON file |
| `questions.jac` | water due, harvest ready, what fits a bed, and the `Spread` walker for "what is affected" |
| `assistant.jac` | the tools the model is given and the streamed chat with its history |
| `main.jac` | the command line, its help and exit statuses |
