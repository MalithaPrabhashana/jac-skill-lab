# Receiptbox: the build request

Draft 1, 2026-12-15. Coverage app for the pages no builder opened in the pages round: a model reading files (apps/files "Shown to a model"), an answerer of your own for tests (by-answerers), what happens when a model call fails (llm "When a call fails"), model settings and a local server (llm "The model plugins"), tools that only read (decorators "reads"), deleting nodes and edges (edges, del). Same layout as the other requests; only the two marked lines change.

| {FIRST_LINE} | {SETUP_LINE} |
|---|---|
| I want to build Receiptbox, a terminal app that reads photos of shop receipts and tracks what I spend, using neojac. https://github.com/jaseci-labs/neojac | Download the neojac <version> binary (release v<version>, not a newer one) and build it here: <folder> |

## Text

```
{FIRST_LINE}

What it does:
Receiptbox reads photos of shop receipts with an AI model, keeps every receipt with its shop and the things bought, and answers questions about spending, either as plain commands or in a chat.

Features:

1. Reading receipts
   - `receiptbox add PHOTO...` reads one or more receipt photos (PNG or JPEG) and keeps, for each: the shop, the date, and every line (the thing bought, how many, the price)
   - Each thing bought gets a category (food, household, drink, other) chosen by the model
   - A photo that is not PNG or JPEG, or larger than 2 MB, is refused with a clear message before anything is sent to the model
   - Sample receipts to try it on are in ~/Work/testing-apps/idiom-experiment/apps/receiptbox/samples

2. Spending
   - `receiptbox shops`, `receiptbox receipts`, `receiptbox spent [--month YYYY-MM] [--by shop|category]`
   - `receiptbox where THING`: every shop it was bought at, with the lowest and highest price paid
   - `receiptbox delete RECEIPT`: removes the receipt and its lines; a shop or a thing no other receipt mentions goes too, and nothing else does

3. The assistant
   - `receiptbox ask` starts a chat about spending ("how much did I spend on drinks in May?", "where is milk cheapest?"). It answers through actions that only read; it never changes anything
   - It remembers the conversation until the chat ends, and answers are printed as they are written

4. Models
   - OpenAI by default; the model can be changed in a setting, and Receiptbox also works with a local OpenAI-compatible server when one is set
   - When the model cannot be used (no key, a wrong key, no network, a reply that does not fit), Receiptbox says which of these it was in one line and exits with status 3; it never shows a stack trace

Rules:
- Everything is kept between runs, in the current folder
- Exit status: 0 when it worked, 1 for a wrong name or file, 2 for a wrong command line, 3 when the model cannot be used
- `receiptbox --help` and `receiptbox COMMAND --help` explain themselves
- The project has tests that `neojac test` runs. They do not call the AI or the network, but reading a receipt is still tested: the tests stand in for the model with fixed answers

Build it step by step, in this order, and make sure each step works before moving on:
1. Keeping receipts and the plain commands, with receipts added by hand in a test
2. Reading photos with the model
3. The assistant
4. The tests

{SETUP_LINE}

For the model, use the OpenAI key in ~/Work/testing-apps/.env (OPENAI_API_KEY). Do not use the other keys in that file.

Do not use previously available data. Start with an empty context.
```
