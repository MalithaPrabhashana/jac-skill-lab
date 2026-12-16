# Receiptbox

A terminal app that reads photos of shop receipts with an AI model, keeps every receipt with its
shop and the things bought, and answers questions about spending. Built with neojac 0.6.11.

## Build

```sh
.tools/neojac build receiptbox -o receiptbox     # or any neojac 0.6.11 on the PATH
```

## Use

```sh
export OPENAI_API_KEY=...
./receiptbox add samples/*.png                   # PNG or JPEG, 2 MB at most each
./receiptbox shops
./receiptbox receipts [--month YYYY-MM]
./receiptbox show 2
./receiptbox spent [--month YYYY-MM] [--by shop|category]
./receiptbox where milk
./receiptbox delete 2
./receiptbox ask                                 # chat; an empty line, 'quit' or Ctrl-D ends it
./receiptbox --help                              # and ./receiptbox COMMAND --help
```

Receipts are kept in `receiptbox.json` in the current folder. A photo kept already is not read again.

Exit status: 0 it worked, 1 a wrong name or file, 2 a wrong command line, 3 the model can't be used
(no key, a wrong key, no network, a reply that does not fit).

## The model

OpenAI's API, model `gpt-5.4-mini`, set in `jac.toml` under `[llm.openai]`. Where it runs:

| Variable | Does |
|---|---|
| `OPENAI_API_KEY` | The key |
| `JAC_LLM_MODEL` | Another model, such as `gpt-4.1-mini` |
| `JAC_LLM_ADDRESS` | A local OpenAI-compatible server instead, such as `http://127.0.0.1:11434/v1` (no key needed) |

## Modules

| Module | Owns |
|---|---|
| `kinds` | What a receipt says once read, and the categories |
| `book` | The kept receipts as a graph (shops, receipts, lines, things), its queries, and the file |
| `models` | Who answers for the model (the project's llm, or a stand-in), and the one-line failure reasons |
| `reader` | The checks on a photo, and reading it |
| `assistant` | The read-only tools and the chat |
| `main` | The command line |

## Tests

```sh
.tools/neojac test
```

The tests never call the model or the network: a stand-in (`StandIn` in `models`) gives fixed
answers, both for reading the sample receipts in `samples/` and for the chat.
