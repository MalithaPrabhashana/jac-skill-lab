# Receiptbox

Receiptbox reads photos of shop receipts with an AI model, keeps every receipt with its shop and the
things bought, and answers questions about spending, as plain commands or in a chat.

## Build

Built with neojac 0.6.11:

```sh
neojac build receiptbox -o receiptbox
```

## Use

```sh
export OPENAI_API_KEY=...
./receiptbox add samples/*.png              # read receipt photos (PNG or JPEG, 2 MB at most)
./receiptbox shops                          # shops, with receipts and what was spent at each
./receiptbox receipts [--month 2026-05]     # receipts, oldest first
./receiptbox show 3                         # one receipt's lines
./receiptbox spent [--month 2026-05] [--by shop|category]
./receiptbox where milk                     # every shop it was bought at, lowest and highest price
./receiptbox delete 3                       # a receipt, and any shop or thing only it mentioned
./receiptbox ask                            # chat about your spending; exit or Ctrl-D ends it
./receiptbox COMMAND --help
```

Receipts are kept in `receiptbox.json` in the current folder. Each thing bought gets a category:
food, household, drink or other. A photo already kept is not read again.

Exit status: 0 it worked, 1 a wrong name or file, 2 a wrong command line, 3 the model cannot be used
(no key, a refused key, no network, an unknown model, or a reply that does not fit).

## The model

OpenAI's API, with `gpt-4.1-mini`. To use another model:

- where it runs: `JAC_LLM_MODEL=gpt-4.1 ./receiptbox add photo.png`
- or for every build: `model` under `[llm.openai]` in `jac.toml`, then build again.

A local OpenAI-compatible server (Ollama, vLLM, LM Studio) needs no key:

```sh
JAC_LLM_ADDRESS=http://127.0.0.1:11434/v1 JAC_LLM_MODEL=<a model it serves that reads images> ./receiptbox add photo.png
```

## Tests

```sh
neojac test
```

The tests call no model and no network: they put a fixed answerer in the model's place, for
reading a receipt and for the chat.
