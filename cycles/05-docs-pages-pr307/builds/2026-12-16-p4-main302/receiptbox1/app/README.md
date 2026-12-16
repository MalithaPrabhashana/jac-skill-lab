# Receiptbox

A terminal app that reads photos of shop receipts with an AI model, keeps every receipt with its
shop and the things bought, and answers questions about what you spent. Built with neojac 0.6.11.

## Build

```sh
neojac build receiptbox -o dist/receiptbox
```

## Use

```sh
export OPENAI_API_KEY=...            # for the model
receiptbox add photos/*.png          # read receipts (PNG or JPEG, 2 MB at most)
receiptbox receipts                  # every receipt, oldest first
receiptbox shops                     # every shop, with receipts and spending
receiptbox spent --month 2026-05 --by category
receiptbox where milk                # each shop, with the lowest and highest price paid
receiptbox delete 2                  # a receipt, and any shop or thing only it mentions
receiptbox ask                       # chat about spending; the assistant only reads
```

`receiptbox --help` and `receiptbox COMMAND --help` explain each command.

Receipts are kept in `receiptbox.json` in the current folder.

Exit status: 0 it worked, 1 a wrong name or file, 2 a wrong command line, 3 the model can't be
used (no key, a refused key, no network, or a reply that doesn't fit). In that last case the
reason is printed on one line.

## The model

OpenAI's `gpt-5.4-mini` by default, set in `jac.toml` under `[llm.openai]`. Where it runs:

| Variable | Sets |
|---|---|
| `OPENAI_API_KEY` | The API key |
| `JAC_LLM_MODEL` | Another model, such as `gpt-5.4` |
| `JAC_LLM_ADDRESS` | An OpenAI-compatible server to use in place of OpenAI's, such as `http://localhost:11434/v1`; a local server needs no key |

## Layout

| Module | Holds |
|---|---|
| `book.jac` | The graph of shops, receipts, lines and things, the queries over it, and `receiptbox.json` |
| `reader.jac` | The checks a photo passes, reading it with the model, and naming why a model failed |
| `assistant.jac` | The chat and its read-only tools |
| `main.jac` | The command line |

## Tests

```sh
neojac test
```

The tests never call a model or the network: they swap in answerers with fixed replies
(`use_reader`, `use_talker`) in place of the model.
