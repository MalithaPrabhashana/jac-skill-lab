# Receiptbox

A terminal app that reads photos of shop receipts with an AI model, keeps each receipt with
its shop and the things bought, and answers questions about your spending, as plain commands
or in a chat. Built with neojac 0.6.11.

## Build

```sh
neojac build receiptbox -o receiptbox     # one executable, nothing else to install
neojac test                               # the tests: no model and no network needed
```

## Use

Receiptbox keeps everything in `receiptbox.json` in the folder you run it in.

```sh
export OPENAI_API_KEY=...                 # needed by `add` and `ask`
receiptbox add photo1.png photo2.jpg      # read receipts (PNG or JPEG, at most 2 MB each)
receiptbox shops                          # shops, with receipts and spending
receiptbox receipts [--month 2026-05]     # receipts, with their numbers
receiptbox spent [--month 2026-05] [--by shop|category]
receiptbox where milk                     # each shop, lowest and highest price for one
receiptbox delete 3                       # a receipt, and any shop or thing only it mentioned
receiptbox ask                            # chat; an empty line, `quit` or Ctrl-D ends it
receiptbox --help                         # and `receiptbox COMMAND --help`
```

Each thing bought gets a category, one of food, household, drink or other, which the model
chooses. The assistant answers through tools that only read; it never changes what is kept.

## The model

| Setting | Where |
|---|---|
| The model | `model` under `[llm.openai]` in `jac.toml` (now `gpt-5.4-mini`), or `JAC_LLM_MODEL` when you run it |
| A local OpenAI-compatible server (Ollama, vLLM, LM Studio) | `JAC_LLM_ADDRESS=http://localhost:11434/v1` and `JAC_LLM_MODEL=<a model it serves>`. No key is needed |
| The key | `OPENAI_API_KEY`, or `JAC_LLM_KEY` |

## Exit status

| Status | Means |
|---|---|
| 0 | It worked |
| 1 | A wrong name or file: no such receipt or thing, a photo that is missing, not PNG or JPEG, or over 2 MB |
| 2 | A wrong command line |
| 3 | The model can't be used: no key, a wrong key, no network, or a reply that doesn't fit. Receiptbox says which in one line |

## Layout

| Module | Holds |
|---|---|
| `model.jac` | What the model reads from a photo: `Reading`, `ReadLine`, `Category` |
| `store.jac` | Shops, receipts, lines and things as a graph, loaded from and saved to `receiptbox.json` |
| `reader.jac` | Checking photos, asking the model, and naming why it failed |
| `assistant.jac` | The chat and its read-only tools |
| `main.jac` | The command line and exit statuses |

Bodies are in `impl/`, and tests are in the `*.test.jac` files beside each module. The tests stand
in for the model with fixed answers.
