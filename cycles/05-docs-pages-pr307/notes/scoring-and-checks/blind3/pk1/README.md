# Plotkeeper

A gardening assistant for the terminal, written in Jac and built with neojac 0.6.11. It keeps track of a
vegetable garden: its beds, what is planted where and when, which plants help or harm each other, and
when each planting needs water.

## Build

```sh
.tools/neojac build plotkeeper -o plotkeeper     # neojac 0.6.11 is kept in .tools/ (not committed)
```

The garden is kept in `plotkeeper.json` in the folder you run it from. The first run starts with 17 plants and 21 helps/harms pairs built in, and no beds.

## Plain commands

```sh
plotkeeper add-bed "bed 2" 6
plotkeeper plant tomato "bed 2" -n 3        # --date YYYY-MM-DD, --anyway beside a plant it harms
plotkeeper beds | bed NAME | plants | pairs PLANT
plotkeeper add-plant kale 3 55 | add-pair kale helps bean
plotkeeper unplant tomato "bed 2" -n 1 | remove-bed NAME
plotkeeper water                            # what needs water today
plotkeeper watered "bed 2" --plant basil    # record a watering
plotkeeper harvest                          # what is ready to harvest
plotkeeper fits "bed 2"                     # what can go in a bed, given what is there
plotkeeper affected basil [--bed "bed 2"]   # what removing basil would affect, however far it goes
plotkeeper --help | plotkeeper COMMAND --help
```

Exit status: 0 when it worked, 1 for a wrong name (or a change the garden refuses, such as a full bed or a
harmful neighbour without `--anyway`), 2 for a wrong command line. `PLOTKEEPER_TODAY=YYYY-MM-DD` fixes
"today".

## The assistant

```sh
export OPENAI_API_KEY=...
plotkeeper chat
```

It uses OpenAI's `gpt-5.4-mini` (`[llm.openai]` in `jac.toml`; `JAC_LLM_MODEL` overrides it). It changes the
garden only through its actions, asks when a request is unclear, and warns and asks before planting next to
a plant that harms or is harmed by one already in the bed.

## Tests

```sh
.tools/neojac test        # 30 tests; none calls the model
```
