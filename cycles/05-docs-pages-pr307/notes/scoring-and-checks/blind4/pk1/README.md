# Plotkeeper

A gardening assistant you talk to in the terminal. It keeps track of a vegetable garden: its
beds, what is planted where and when, which plants help or harm each other when they share a bed,
and when each planting needs water. Written in Jac and built with neojac 0.6.11.

## Build

```sh
neojac build plotkeeper -o dist/plotkeeper
```

The garden is kept in `plotkeeper.json` in the folder you run it from. Without the file, the
garden starts with no beds and the built-in plants and pairs.

## Plain commands

```sh
plotkeeper add-bed "bed 2" 6                     # a bed with room for 6 plants
plotkeeper plant tomato "bed 2" -n 3             # --date YYYY-MM-DD, --force
plotkeeper beds | plants | pairs
plotkeeper add-plant okra --water 3 --harvest 60
plotkeeper add-pair okra helps pepper            # or: harms
plotkeeper remove tomato "bed 2" -n 1            # without -n: all of it
plotkeeper remove-bed "bed 2"
plotkeeper watered "bed 2" [basil]               # record watering (--date)
plotkeeper water                                 # what needs water today
plotkeeper harvest                               # what is ready to harvest
plotkeeper fits "bed 2"                          # what can go in a bed
plotkeeper affected basil [--bed "bed 2"]        # what removing basil affects
plotkeeper --today 2027-01-10 water              # act as if it were another day
```

Bed and plant names are loose: `2` finds `bed 2`, `tomatoes` finds `tomato`.
`plotkeeper --help` and `plotkeeper COMMAND --help` explain each command.

Exit status: 0 it worked, 1 a wrong name, 2 a wrong command line, 3 refused (no room, a harmful
neighbour without `--force`, an unreadable garden file, or `chat` without a key).

## The assistant

```sh
OPENAI_API_KEY=... plotkeeper chat
```

It reads and changes the garden only through the same actions as the commands, and changes only
what you ask for. Before planting next to a plant that harms it (or that it harms) it says so and
asks first. If a request is unclear it asks. It keeps the conversation until the chat ends
(`quit` or Ctrl-D), and prints answers as they are written. The model is set in `jac.toml`
(`gpt-4.1-mini`); `JAC_LLM_MODEL` overrides it.

## Tests

```sh
neojac test
```

The tests cover the garden, the store, the questions, the assistant's actions and the command
line's exit statuses. None of them calls the model.
