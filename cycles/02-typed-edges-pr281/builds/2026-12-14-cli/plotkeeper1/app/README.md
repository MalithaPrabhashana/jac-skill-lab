# Plotkeeper

A gardening assistant for the terminal. It keeps track of a vegetable garden's beds, what is
planted where and when, which plants help or harm each other, and when each planting needs
water. Talk to it with `plotkeeper chat`, or use the plain commands.

Written in Jac and built with neojac 0.6.11.

## Build, test, run

```sh
neojac build plotkeeper -o plotkeeper     # the program, ./plotkeeper
neojac test                               # every test; none calls the AI
./plotkeeper --help
```

The garden is kept in `plotkeeper.json` in the folder you run it from. A folder with no file
starts with 15 plants and 21 built-in help/harm pairs, and no beds.

## Commands

| Command | Does |
|---|---|
| `beds` | List the beds and what is in each |
| `bed NAME` | Show one bed: room, plantings, when planted and last watered |
| `add-bed NAME ROOM` | Add a bed with room for ROOM plants |
| `remove-bed NAME` | Remove a bed and its plantings |
| `plants` | List the plants, with days between watering and days to harvest |
| `add-plant NAME WATER_DAYS HARVEST_DAYS` | Add a plant |
| `companions [PLANT]` | List which plants help or harm each other |
| `relate PLANT helps\|harms OTHER` | Add a pair |
| `plant BED PLANT [COUNT] [--date D] [--force]` | Plant; refuses with no room, or next to a plant it harms or is harmed by unless `--force` |
| `remove BED PLANT [COUNT]` | Take plants out, newest first; all when COUNT is left out |
| `watered BED [PLANT] [--date D]` | Record a watering |
| `water [--date D]` | What needs water (today by default) |
| `harvest [--date D]` | What is ready to harvest |
| `fits BED` | What can go in a bed, given what is already there |
| `affected PLANT [--bed BED]` | If PLANT were removed: every planting it helps, those they help, and so on, each once |
| `chat` | Talk to the assistant |

Beds are found ignoring case and the word "bed" (`2`, `bed 2` and `Bed 2` are one bed); plants
are found by their plural too (`tomatoes`).

A plant helps or harms another only when they share a bed. Pairs are directed: "basil helps
tomato" does not mean tomato helps basil. A harm in either direction blocks planting without
`--force`.

Exit status: 0 when it worked, 1 for a wrong name (a bed or plant that is not there, or one that
already is), 2 for a wrong command line, 3 when the garden refuses a change (no room, a harmful
neighbour without `--force`, or `chat` without an API key).

## The assistant

`plotkeeper chat` needs `OPENAI_API_KEY` in the environment. It uses OpenAI's `gpt-5.4-mini`
(set in `jac.toml`; `JAC_LLM_MODEL=<model>` overrides it). The answer is printed as it is written,
the conversation is kept until the chat ends (`quit`, or end of input), and each change it makes
is shown as `[tool name]`.

The assistant sees and changes the garden only through the same actions the commands use. It is
told to change only what you ask for, and to ask when a request is unclear (which bed?). The rule
about harmful neighbours is also enforced in the planting action itself: it refuses unless it is
called with the user's confirmation, which the assistant may give only after warning you and
hearing yes.

## Layout

| Module | Owns |
|---|---|
| `garden.jac` | Beds, plants, pairs and plantings as nodes and edges; the file they are kept in |
| `questions.jac` | Water due, ready to harvest, what fits a bed, and the `Affected` walker |
| `assistant.jac` | The assistant's actions (tools), the model call, and the chat loop |
| `main.jac` | The command line |

Bodies are in `impl/`, tests in `test/`. The tests run the chat loop with a scripted answerer in
place of the model.
