# Receiptbox

Read photos of shop receipts with an AI model, keep every receipt with its shop and the
things bought, and ask about your spending, by command or in a chat.

## Build

```sh
neojac build receiptbox -o dist/receiptbox     # neojac 0.6.11
```

## Use

Receipts are kept in `receiptbox.json` in the folder you run it in.

```sh
receiptbox add PHOTO...                         # PNG or JPEG, 2 MB at most
receiptbox shops
receiptbox receipts
receiptbox spent [--month YYYY-MM] [--by shop|category]
receiptbox where THING                          # each shop, lowest and highest price
receiptbox delete RECEIPT                       # by its number from `receipts`
receiptbox ask                                  # chat; it only reads, never changes
receiptbox --help, receiptbox COMMAND --help
```

Exit status: 0 worked, 1 wrong name or file, 2 wrong command line, 3 the model cannot be used.

## The model

| Setting | Meaning |
|---|---|
| `OPENAI_API_KEY` | The OpenAI key (the default provider) |
| `JAC_LLM_MODEL` | Another model than the default, `gpt-5.4-mini` (`[llm.openai] model` in `jac.toml` at build time) |
| `JAC_LLM_ADDRESS` | A local OpenAI-compatible server, such as `http://localhost:11434/v1`; it needs no key |

## Tests

```sh
neojac test
```

The tests never call a model or the network: they stand in for it with fixed answers.
