# Plotkeeper

A gardening assistant you talk to in the terminal. It keeps track of a vegetable garden: its
beds, what is planted where and when, which plants help or harm each other in a bed, and when
each planting needs water.

## Build

Built with neojac 0.6.11:

```sh
neojac build plotkeeper -o plotkeeper
```

## Use

The garden is kept in `plotkeeper.json` in the current folder (`PLOTKEEPER_FILE` names another
file). A new garden starts with 18 plants and 23 built-in pairs of plants that help or harm each other.

```sh
plotkeeper add-bed "bed 2" 6          # a bed with room for 6 plants
plotkeeper plant 2 tomatoes 3         # '2' finds 'bed 2'; plurals are understood
plotkeeper plant 2 fennel             # refused: fennel harms tomato (--anyway goes ahead)
plotkeeper beds | plants | pairs [PLANT]
plotkeeper water [--on DATE]          # what needs water today
plotkeeper watered BED [PLANT]        # record watering
plotkeeper harvest [--on DATE]        # what is ready to harvest
plotkeeper fits BED                   # what can go in a bed, given what is there
plotkeeper impact PLANT [--bed BED]   # what removing a plant affects, however far it goes
plotkeeper unplant BED PLANT [COUNT]
plotkeeper add-plant NAME --water-every DAYS --harvest-after DAYS
plotkeeper pair PLANT helps|harms OTHER [--both-ways]
plotkeeper chat                       # talk to the assistant
```

`plotkeeper --help` and `plotkeeper COMMAND --help` explain each command.

Exit status: 0 when it worked, 1 for a wrong name, 2 for a wrong command line, 3 when the
garden refuses a change (a full bed, a name already taken, a plant next to one it harms).

`PLOTKEEPER_TODAY=YYYY-MM-DD` fixes what "today" is.

## The assistant

`plotkeeper chat` needs `OPENAI_API_KEY`. The model is set in `jac.toml` under
`[llm.openai]`, or with `JAC_LLM_MODEL`. The assistant reads and changes the garden only
through the same actions as the commands. It asks when a request is unclear, and it warns
before planting next to a plant that harms it, planting only after you say yes.

## Tests

```sh
neojac test
```

The tests build small gardens and call the commands, the questions and the assistant's tools
directly. They never call the model.
