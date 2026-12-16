# Receiptbox

Reads photos of shop receipts with an AI model, keeps every receipt with its shop and
the things bought, and answers questions about spending. Built with neojac 0.6.11.

```sh
neojac build receiptbox -o receiptbox     # build the program
export OPENAI_API_KEY=...                 # the model's key

./receiptbox add photo1.png photo2.jpg    # read receipts (PNG or JPEG, 2 MB at most)
./receiptbox shops
./receiptbox receipts [RECEIPT]
./receiptbox spent [--month YYYY-MM] [--by shop|category]
./receiptbox where THING
./receiptbox delete RECEIPT
./receiptbox ask                          # chat; quit or Ctrl-D ends it
```

Data is kept in `receiptbox.json` in the current folder.

**The model.** OpenAI's `gpt-5.4-mini` by default (`jac.toml`, `[llm.openai]`). To change it
for one folder, write `receiptbox.ini` there:

```ini
[model]
name = gpt-5.4-mini
address = http://localhost:11434/v1   ; a local OpenAI-compatible server, which needs no key
```

`JAC_LLM_MODEL` and `JAC_LLM_ADDRESS` in the environment take precedence over the file.

**Exit status.** 0 when it worked, 1 for a wrong name or file, 2 for a wrong command line,
3 when the model cannot be used (no key, a wrong key, no network, a reply that does not fit).

**Tests.** `neojac test` runs them. They never call a model or the network: a stand-in
answerer gives fixed replies in place of the model.

| Module | Owns |
|---|---|
| `store.jac` | The graph of shops, receipts, lines and things; loading and saving it; the queries |
| `reader.jac` | Checking a photo, and reading it with the model |
| `assistant.jac` | The chat and its read-only (`@reads`) tools |
| `main.jac` | The command line, output and exit status |
