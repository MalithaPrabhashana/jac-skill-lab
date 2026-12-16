# Plotkeeper

A gardening assistant you talk to in the terminal. It keeps track of a vegetable garden: its
beds, what is planted where and when, which plants help or harm each other when they share a
bed, and when each planting needs water. Built with neojac 0.6.11.

## Build

```sh
neojac build plotkeeper -o dist/plotkeeper
```

The garden is kept in `plotkeeper.json` in the folder you run it from. A new garden starts with
19 plants and 17 built-in pairs (11 helps, 6 harms); `plotkeeper pairs` lists them.

## Plain commands

```sh
plotkeeper add-bed 2 --room 6            # a bed with room for 6 plants
plotkeeper plant tomato 2 --count 3      # refused next to a bad neighbour unless --anyway
plotkeeper beds                          # beds and what is in them
plotkeeper water                         # what needs water today (--today DATE to ask as of a day)
plotkeeper watered 2 [tomato]            # record a watering
plotkeeper harvest                       # what is ready to harvest
plotkeeper fits 2                        # what can go in bed 2, given what is there
plotkeeper affected basil [--bed 2]      # what removing basil would affect, helpers of helpers too
plotkeeper remove tomato 2 [--count 1]   # take a plant out
plotkeeper plants | pairs                # the plants known, and who helps or harms whom
plotkeeper add-plant kale --water 3 --harvest 60
plotkeeper relate basil helps pepper     # or: harms
plotkeeper remove-bed 2
```

`plotkeeper --help` and `plotkeeper COMMAND --help` explain each one.

Exit status: 0 it worked, 1 a wrong name (no such bed or plant, or a name already taken),
2 a wrong command line, 3 it could not be done (a full bed, a bad neighbour, a contradiction,
or no `OPENAI_API_KEY` for chat).

## The assistant

```sh
OPENAI_API_KEY=... plotkeeper chat
```

You talk in plain words ("put three tomatoes in bed 2", "what can go next to the basil?", "what
needs water today?"). It reads and changes the garden through the same actions as the plain
commands, streams its answers, remembers the conversation until the chat ends, asks when a
request is unclear, and asks before planting next to a plant that harms or is harmed by it.
Every change it makes is echoed in brackets. The model is set in `jac.toml` (`[llm.openai]`).

## Tests

```sh
neojac test
```

The tests cover the garden, the questions, the command line's exit statuses and the assistant's
actions; none of them calls the model.
