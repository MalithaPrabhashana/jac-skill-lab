# Receiptbox

A terminal app that reads photos of shop receipts with an AI model, keeps every receipt with its
shop and the things bought, and answers questions about spending. Built with neojac 0.6.11.

```sh
neojac build receiptbox -o receiptbox        # the program, ./receiptbox
export OPENAI_API_KEY=...                    # the model's key
./receiptbox add photo1.png photo2.jpg       # read receipts (PNG or JPEG, 2 MB at most)
./receiptbox shops
./receiptbox receipts [--month YYYY-MM]
./receiptbox show RECEIPT
./receiptbox spent [--month YYYY-MM] [--by shop|category]
./receiptbox where THING
./receiptbox delete RECEIPT
./receiptbox ask ["a question"]              # chat about spending; it only reads
./receiptbox config [model|server] [VALUE] [--unset]
```

Everything is kept in `receiptbox.db` in the folder the program is run in.

## The model

OpenAI's `gpt-5.4-mini` by default (`[llm.openai] model` in `jac.toml`). Change it with
`receiptbox config model NAME` (or `JAC_LLM_MODEL`). To use a local OpenAI-compatible server
instead, `receiptbox config server http://localhost:11434/v1` and pick a model it serves; the
OpenAI key is not sent to it (a key the server needs goes in `JAC_LLM_KEY`).

## Exit status

0 it worked, 1 a wrong name or file, 2 a wrong command line, 3 the model cannot be used (no key,
a wrong key, no network, a reply that does not fit: said in one line).

## Tests

`neojac test` runs them. They do not call the model or the network: stand-ins answer in its place
with fixed replies, for reading a receipt and for the chat.
