# Plotkeeper

A gardening assistant you talk to in the terminal. It keeps track of a vegetable garden: its beds,
what is planted where and when, which plants help or harm each other when they share a bed, and
when each planting needs water. Written in Jac and built with neojac 0.6.11.

## Build

```sh
neojac build plotkeeper -o plotkeeper      # writes ./plotkeeper
```

The neojac used to build it is release v0.6.11 (`neojac version`). In this checkout it sits in
`.tools/neojac`, which git ignores.

## Use

The garden is kept in `plotkeeper.json` in the current folder. A folder with no such file starts
with no beds and the built-in plants and pairs (21 plants, 22 pairs).

```sh
plotkeeper add-bed "bed 2" 8               # a bed with room for 8 plants
plotkeeper plant 2 tomatoes 3              # "bed 2" or "2"; plurals are fine
plotkeeper plant 2 fennel                  # refused: fennel harms tomato
plotkeeper plant 2 fennel --anyway         # planted all the same
plotkeeper watered 2 --on 2026-12-14       # the whole bed, or name one plant
plotkeeper water                           # what needs water today
plotkeeper harvest                         # what is ready to harvest
plotkeeper fits 2                          # what can go in bed 2, given what is there
plotkeeper neighbours basil                # what grows well or badly next to basil
plotkeeper affected squash                 # if squash were removed, what is affected
plotkeeper chat                            # talk to the assistant
```

Other commands: `beds`, `bed`, `remove-bed`, `plants`, `add-plant`, `pairs`, `add-pair`,
`unplant`, `plantings`. `plotkeeper --help` lists them all, and `plotkeeper COMMAND --help`
explains one. `--on DATE` lets `water`, `harvest`, `plant` and `watered` use a day other than
today.

Exit status: 0 when it worked; 1 for a wrong name (a bed or plant that does not exist), and for a
change the garden refuses (a full bed, a harmful neighbour without `--anyway`, a duplicate);
2 for a wrong command line (an unknown command, a missing or malformed argument, a bad date or a
number below 1).

### How the answers are worked out

- **Water:** a planting needs water when at least its plant's days between watering have passed
  since it was last watered, or since it was planted if it never was.
- **Harvest:** a planting is ready once its plant's days to harvest have passed since planting.
- **Harm:** a plant clashes with a bed if it harms something there, or something there harms it.
- **Help:** pairs have a direction ("basil helps tomato"). Help only counts between plantings in the
  same bed.
- **Affected:** removing X affects every planting X helps in the same bed, then every planting
  those help, and so on, however far it goes. Each planting is listed once, even where help
  goes round in a loop (corn helps beans, beans help corn).

## The assistant

`plotkeeper chat` talks to an OpenAI model (`gpt-5.4-mini`, set in `jac.toml` under
`[llm.openai]`; `JAC_LLM_MODEL` overrides it when you run it). It needs `OPENAI_API_KEY` in the
environment. Without it, `chat` says so and exits with 1. To use the key kept in a `.env` file:

```sh
OPENAI_API_KEY="$(grep '^OPENAI_API_KEY=' /path/to/.env | cut -d= -f2-)" plotkeeper chat
```

- It reads and changes the garden only through its tools, which are the same functions the plain
  commands use. Every change is saved straight away.
- It remembers the conversation until the chat ends (`exit`, `quit`, or Ctrl-D).
- Answers are printed as they are written.
- If a request is unclear (which bed? how many?), it asks.
- Before planting next to a plant that harms, or is harmed by, something in the bed, it says so
  and asks. The program enforces this as well as the prompt: `plant_in_bed` accepts
  `confirmed_harm` only for a clash it warned about in an earlier turn, so the model cannot
  plant before the user has had a chance to answer.

## Layout

| Module | What it holds |
|---|---|
| `garden.jac` | Nodes `Bed`, `Plant` and `Planting`; edges `Holds`, `Of`, `Helps` and `Harms`; the built-in list; loading and saving `plotkeeper.json` |
| `questions.jac` | Water, harvest, what fits, neighbours, the `Affected` walker, and the text the commands print |
| `assistant.jac` | The model's tools, the streaming `converse` function (`by llm()`), and the chat loop |
| `main.jac` | The command line (argparse) and exit statuses |

Each module's code is in `impl/<module>.impl.jac`; `archwire.jac` wires the modules together.

## Tests

```sh
neojac test
```

36 tests across the four modules. They never call the model: the assistant's tests call its
tools directly and check the harm confirmation rule, and the chat test runs without a key. The
tests for `garden` and `main` are in annexes (`garden.test.jac`, `main.test.jac`). The tests for
`questions` and `assistant` are in the modules themselves because they build a sample garden with
`garden` functions. neojac only lets a module receive a name from another module if that module's
own code uses it, and test annexes don't count as use, but test blocks in the module do.
