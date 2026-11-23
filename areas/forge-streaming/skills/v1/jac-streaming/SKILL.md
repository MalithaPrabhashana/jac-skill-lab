---
name: jac-streaming
description: Load when streaming a model's answer to the page word-by-word or token-by-token, like ChatGPT's replies typing themselves out, or any "answer appears gradually / progressively / live" chat feature in a Jac web app.
---

# Streaming an answer to the page (jac 0.39)

Real streaming is a backend generator handed to `report`, not a client-side typing
animation played after the full answer already arrived. A client-only reveal (sleep then
fade in words, or a JS `setInterval` over the finished text) cannot show the start of the
reply "while the rest is still coming in" — write the generator pattern below instead.

```jac
import from typing { Generator }

def:pub ask(chat_id: str, question: str) -> None {
    c = find_chat(chat_id);
    if c is None { return; }
    add_message(chat_id, "user", question);   # commit the turn before `report`, see below

    def stream -> Generator[str, None, None] {
        full = generate_reply(question);       # one normal call, full text back
        for w in full.split(" ") {
            time.sleep(0.05);
            yield w + " ";
        }
    }
    report stream();
}
```

- `report <generator>()` is what turns the response into a live SSE stream the browser
  receives piece by piece; a plain `return`/`report <str>` sends it all at once. The model
  call itself is not token-streamed here — call byLLM once for the full text, then yield it
  out piece by piece with a short `time.sleep` between pieces for the gradual reveal.
- **Node/edge writes inside the generator body never commit** — verified: an `add_message`
  (or any `++>`/`del`) placed after a `yield` is silently lost, because the request's normal
  commit happens before the generator is driven. Save the user's turn *before* `report
  stream()`. Save the assistant's final reply from the **client**, after it has accumulated
  the full streamed text, with a normal awaited call back to the backend — not from inside
  `stream`.
- The SSE body looks like `data: "word "` per chunk (JSON-encoded) and ends with an
  `event: end` frame followed by `data: {}`. On the client, split on blank lines into
  frames, and for each `data: ` line that is not inside an `event:` frame, do
  `JSON.parse(line.slice(6))` and append that — not the raw substring. Skipping the
  `JSON.parse` leaves literal quotes/backslashes in the displayed text; not skipping the
  `event: end` frame appends a stray `{}` to the reply.
- Client read loop: `fetch(...)`, then `resp.body.getReader()`, decode with
  `TextDecoder`, buffer partial frames across reads (don't assume one `read()` is one
  frame), and track the accumulated text in a `pending`/`streaming` state var shown next to
  a busy indicator (e.g. a blinking cursor or "Replying..."). Clear both only once the
  reader reports `done` and the finished message has been reloaded from the backend.
- Reset the `pending`/`streaming` state whenever you start a new conversation or switch to
  another one (not just on send) — otherwise a reply still streaming in one conversation
  shows up stuck in whichever conversation you switch to next.
- A `by llm()` call with no `glob llm = Model(...)` declared still passes `jac check` and
  `jac build`; it silently falls back to a default model/provider and only fails at request
  time. Always declare the model explicitly: `glob reply_llm = Model(model_name="gpt-4o-mini");`
  then `def generate_reply(...) -> str by reply_llm();`.
