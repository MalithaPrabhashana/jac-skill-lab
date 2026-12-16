# Receiptbox

A terminal app that reads photos of shop receipts with an AI model, keeps every receipt with its
shop and the things bought, and answers questions about spending. Built with neojac 0.6.11.

## Build

```sh
neojac build receiptbox -o receiptbox
```

## Use

Everything is kept in `receiptbox.json` in the folder you run it from.

```sh
receiptbox add PHOTO...                      # read PNG or JPEG receipts (2 MB at most each)
receiptbox shops
receiptbox receipts [--month YYYY-MM] [--lines]
receiptbox spent [--month YYYY-MM] [--by shop|category]
receiptbox where THING                       # each shop, with the lowest and highest price for one
receiptbox delete RECEIPT                    # also drops a shop or thing no other receipt mentions
receiptbox ask                               # chat about spending; it only reads
```

`receiptbox --help` and `receiptbox COMMAND --help` explain each command.

## The model

| Setting | Meaning |
|---|---|
| `OPENAI_API_KEY` | The key for OpenAI's API, used by default |
| `JAC_LLM_MODEL` | The model to ask; `gpt-5.4-mini` when unset (`model` under `[llm.openai]` in `jac.toml` is the built-in default) |
| `JAC_LLM_ADDRESS` | A local OpenAI-compatible server to use instead, such as `http://127.0.0.1:11434/v1`; it needs no key |

When the model can't be used, Receiptbox says why in one line (no key, a wrong key, no network,
a reply that does not fit) and exits with status 3.

Exit status: 0 it worked, 1 a wrong name or file, 2 a wrong command line, 3 the model could not be used.

## Layout

| Module | Owns |
|---|---|
| `store.jac` | The graph (shops, receipts, things; `Issued` and `Line` edges) and the file it is kept in |
| `reader.jac` | Checking photos, reading them `by llm()`, and naming why the model failed |
| `assistant.jac` | The chat: `@reads` tools and a streamed answer that keeps the conversation |
| `main.jac` | The command line |

## Tests

```sh
neojac test
```

The tests never call a model or the network: `READER` (reading a receipt) and `STANDIN` (the chat)
are replaced by stand-ins that give fixed answers.
