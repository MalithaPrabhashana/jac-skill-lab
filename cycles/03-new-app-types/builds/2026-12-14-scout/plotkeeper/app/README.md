# Plotkeeper

A gardening assistant you talk to in the terminal. It keeps track of a vegetable garden: its beds,
what is planted where and when, which plants help or harm each other, and when each planting needs
water. Written in Jac and built with neojac 0.6.11.

## Build, test, run

```sh
./.tools/neojac build plotkeeper -o plotkeeper   # the program, ./plotkeeper
./.tools/neojac test                             # the tests; none of them calls the AI
./plotkeeper --help
```

`.tools/neojac` is the neojac 0.6.11 macOS arm64 binary from the v0.6.11 release (git-ignored).

The garden is kept in `plotkeeper.json` in the folder you run `plotkeeper` from. A garden that has
no file yet starts with 20 built-in plants and 23 built-in pairs (14 helps, 9 harms).

## Commands

| Command | What it does |
|---|---|
| `beds` | List the beds and what is in them |
| `bed add NAME CAPACITY`, `bed remove NAME` | Add a bed, or remove an empty one |
| `plants`, `plants add NAME --water-every D --harvest-after D` | List the plants, or add one |
| `pairs`, `pairs add {helps,harms} PLANT OTHER` | List the pairs, or record one |
| `plantings` | List every planting |
| `plant PLANT BED [-n N] [--date D] [--yes]` | Plant something. Refused when the bed has no room, or, without `--yes`, when it would share the bed with a plant it harms or is harmed by |
| `unplant PLANT BED [-n N]` | Take some (or all) out, oldest first |
| `water` | What needs water today |
| `watered BED [PLANT] [--date D]` | Record a watering |
| `harvest` | What is ready to harvest |
| `fits BED` | What can go in a bed, given what is there, best companions first |
| `companions PLANT` | What a plant helps, is helped by, harms and is harmed by |
| `affected PLANT` | If PLANT is removed: every planting it helps, every planting those help, and so on, each listed once |
| `chat` | Talk to the assistant |

`--today YYYY-MM-DD` before the command makes it act as if today were that date. Every command
explains itself with `plotkeeper COMMAND --help`. Bed names match with or without "bed"
(`2` finds `bed 2`), and plant names match in the plural (`tomatoes` finds `tomato`).

Exit status: 0 it worked, 1 a wrong name (unknown, or already taken, or a bad date), 2 a wrong
command line, 3 the garden refused the change (no room, a clash without `--yes`, a bed that still
has plantings, chat with no API key).

## What the rules mean

- "A helps B" is directed, and only counts when A and B share a bed. A clash is checked both
  ways: planting B next to A is a clash if either harms the other.
- A planting needs water when the days since it was last watered are at least the plant's days
  between watering. Planting counts as a watering. It is ready to harvest when it is at least the
  plant's days to harvest old.
- `affected X` starts at every planting of X and follows "helps" to plantings in the same bed,
  as far as it goes; a walker keeps a set of what it has seen, so rings (bean → corn → squash →
  bean) end and nothing is listed twice. X's own plantings are never listed.

## The assistant

```sh
OPENAI_API_KEY=... ./plotkeeper chat
```

It uses OpenAI's `gpt-5.4-mini` (set in `jac.toml` under `[llm.openai]`; `JAC_LLM_MODEL` overrides
it). The answer is printed as it is written, and the conversation is remembered until the chat ends
(`quit` or Ctrl-D). The model reads and changes the garden only through tools that call the same
code as the commands. When planting would put a plant next to one it harms, the tool refuses and
tells the model to ask; the program itself only lets a confirmed planting through after a warning
was given in an earlier message of the chat, so a clash is never planted without the user's yes.
