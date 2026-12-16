# Receiptbox

Reads photos of shop receipts with an AI model, keeps every receipt with its shop and the things
bought, and answers questions about spending, as plain commands or in a chat.

```sh
neojac build receiptbox -o dist/receiptbox        # built with neojac 0.6.11

receiptbox add PHOTO...                           # read receipt photos (PNG or JPEG, 2 MB at most)
receiptbox shops
receiptbox receipts [--month YYYY-MM] [--lines]
receiptbox spent [--month YYYY-MM] [--by shop|category]
receiptbox where THING                            # every shop, lowest and highest price paid
receiptbox delete RECEIPT
receiptbox ask                                    # chat about spending; it only reads
receiptbox --help, receiptbox COMMAND --help
```

Receipts are kept in `receiptbox.json` in the current folder.

Exit status: 0 when it worked, 1 for a wrong name or file, 2 for a wrong command line, 3 when the
model cannot be used (no key, a wrong key, no network, a reply that does not fit), said in one line.

## The model

OpenAI's API, with the key in `OPENAI_API_KEY`. The model is `gpt-5.4-mini`, set in `jac.toml`
under `[llm.openai]`; `JAC_LLM_MODEL` names another where the program runs. A local
OpenAI-compatible server (Ollama, vLLM, ...) is used in its place when `JAC_LLM_ADDRESS` names it,
such as `JAC_LLM_ADDRESS=http://localhost:11434/v1 JAC_LLM_MODEL=llava`; no key is needed for one.

## Layout

| Module | Owns |
|---|---|
| `ledger` | Shops, things, receipts and lines as a graph, saved to and loaded from the folder's file |
| `spending` | Totals, `where`, and the text each command prints |
| `reading` | Checking photos and asking the model to read them |
| `assistant` | The chat and its tools, which only read (`@reads`) |
| `trouble` | Why the model could not be used, in one line |
| `main` | The command line |

`neojac test` runs the tests. They never call a model: they stand in for it with fixed answers
(`use_reader`, `use_chatter`).
