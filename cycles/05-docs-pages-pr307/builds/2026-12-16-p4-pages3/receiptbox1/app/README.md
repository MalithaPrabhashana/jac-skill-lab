# Receiptbox

A terminal app that reads photos of shop receipts with an AI model, keeps every receipt with its
shop and the things bought, and answers questions about spending. Built with neojac 0.6.11.

## Build

```sh
.tools/neojac build receiptbox -o dist/receiptbox --release
```

(`.tools/neojac` is the neojac 0.6.11 binary; it is not committed. Any neojac 0.6.11 works.)

## Use

Everything is kept in `receiptbox.json` in the current folder.

```sh
export OPENAI_API_KEY=...
receiptbox add photo1.png photo2.jpg      # read receipts with the model and keep them
receiptbox shops                          # shops, receipts and what was spent at each
receiptbox receipts [--month YYYY-MM] [--shop NAME] [--short]
receiptbox spent [--month YYYY-MM] [--by shop|category]
receiptbox where milk                     # each shop, lowest and highest price for one
receiptbox delete 3                       # a receipt, and shops or things only it mentions
receiptbox ask                            # chat about spending; empty line or Ctrl-D ends it
receiptbox ask "where is milk cheapest?"  # one question, no chat
receiptbox --help, receiptbox COMMAND --help
```

Photos must be PNG or JPEG (known by their bytes) and at most 2 MB; anything else is refused
before anything is sent to the model. A photo kept already is skipped.

Exit status: 0 it worked, 1 a wrong name or file, 2 a wrong command line, 3 the model can't be
used (no key, a wrong key, no network, a reply that does not fit) — said in one line.

## The model

OpenAI's API by default, with the model `jac.toml` names under `[llm.openai]` (`gpt-5.4-mini`).
Where it runs:

| Variable | Does |
|---|---|
| `OPENAI_API_KEY` | The key |
| `JAC_LLM_MODEL` | Another model, such as `gpt-5.4` |
| `JAC_LLM_ADDRESS` | A local OpenAI-compatible server, such as `http://127.0.0.1:11434/v1` (no key needed) |
| `RECEIPTBOX_DEBUG=1` | Shows the API's own reply when the model fails, and the assistant's tool calls |

## Tests

```sh
.tools/neojac test
```

They never call the model or the network: the tests replace the reader and the chat's answerer
with stand-ins that give fixed answers.
