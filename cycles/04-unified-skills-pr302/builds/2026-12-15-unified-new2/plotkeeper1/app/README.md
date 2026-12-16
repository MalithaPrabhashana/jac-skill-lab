# Plotkeeper

A gardening assistant you talk to in the terminal. It keeps track of a vegetable garden: its beds,
what is planted where and when, which plants help or harm each other when they share a bed, and
when each planting needs water. Written in Jac and built with neojac 0.6.11.

## Build

```sh
neojac build plotkeeper -o plotkeeper
```

The garden is kept in `plotkeeper.json` in the folder you run `plotkeeper` from.

## Talk to it

```sh
export OPENAI_API_KEY=...        # the assistant runs on OpenAI
./plotkeeper chat
```

```text
you> put three tomatoes in bed 2
you> what can go next to the basil?
you> what needs water today?
you> if I remove the basil, what is affected?
```

It changes the garden only when asked. Before planting next to a plant that harms the new one, or
that the new one harms, it says so and waits for a yes. When a request is unclear it asks. It
remembers the conversation until you type `exit` or press Ctrl-D. The model is `gpt-5.4-mini`, set
in `jac.toml` under `[llm.openai]`; `JAC_LLM_MODEL` overrides it when you run it.

## Commands

Every read and change the assistant can make is also a plain command:

| Command | Does |
|---|---|
| `beds`, `show BED` | List the beds and their plantings |
| `add-bed NAME SIZE`, `remove-bed BED [--force]` | Add or remove a bed |
| `plants`, `add-plant NAME --water DAYS --harvest DAYS` | List or add kinds of plant |
| `pairs [PLANT]`, `add-pair A helps\|harms B` | List or add which plants help or harm each other |
| `plant BED PLANT [COUNT] [--yes]` | Plant; next to a harmful plant only with `--yes` |
| `unplant BED PLANT [COUNT]` | Take plants out, newest first (all when no count is given) |
| `watered BED [PLANT]` | Record a watering |
| `water`, `harvest` | What needs water today, what is ready to harvest |
| `fits BED` | What can go in a bed, given what is already there |
| `affected PLANT [--bed BED]` | What removing a plant affects: every planting it helps, those they help, and so on |

`plant`, `watered`, `water`, `harvest` and `chat` take `--today YYYY-MM-DD` to count from another
day. `plotkeeper --help` and `plotkeeper COMMAND --help` explain each.

A plant helps or harms only the plantings it shares a bed with. 20 kinds of plant and 20 pairs
are built in.

Exit status: 0 it worked, 1 a wrong name, 2 a wrong command line, 3 refused (no room, plants that
harm each other without `--yes`, no API key for `chat`, an unreadable garden file).

## Tests

```sh
neojac test
```

The tests do not call the AI: they cover the garden, the questions, the commands and their exit
status, and the assistant's tools.
