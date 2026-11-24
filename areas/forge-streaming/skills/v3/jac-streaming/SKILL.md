---
name: jac-streaming
description: Load when streaming a model's answer to the page word-by-word or token-by-token, like ChatGPT's replies typing themselves out, or any "answer appears gradually / progressively / live" chat feature in a Jac web app.
---

# Streaming an answer to the page (jac 0.39)

Streaming goes inside the app's login, not instead of it: build login and per-user data as in
jac-webapp-auth-pages first, then add the stream as below.

Real streaming is a backend generator handed to `report`, turning the response into a live
SSE stream the browser gets piece by piece. `return`/`report <str>`, and any client-only
reveal (fade-in words, a JS `setInterval` over finished text), send it all at once and can't
show the start while the rest is still coming. The model call itself isn't token-streamed -
call byLLM once for the full text, then yield it out with a short `time.sleep` between
pieces.

```jac
import time;
import from typing { Generator }
import from jaclang.byllm.lib { Model }

glob reply_llm = Model(model_name="gpt-4o-mini");

def generate_reply(question: str) -> str by reply_llm();

def:protect ask(chat_id: str, question: str) -> None {   # per-user: needs the login token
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

- `glob reply_llm = Model(...)` needs `import from jaclang.byllm.lib { Model }` above it.
  Without it, `jac check`/`jac build` still pass (only a warning), but the server crashes at
  startup with "name 'Model' is not defined", and *every* function in that module 500s as
  "Function could not be loaded" - a broken "create chat" or "send" button is often this,
  not a bug in that button's own code. No internet is needed: use
  `Model(model_name="gpt-4o-mini")`, never a hand-rolled `requests.post`.
- A plain `import time;` ends with `;`; `import from mod { Name }` never does. Mixing them
  on one line with no `;` between, or adding a `;` after the closing `}`, both fail to
  parse - put each on its own line, plain imports first.
- **Node/edge writes inside the generator body never commit** - `add_message` (or any
  `++>`/`del`) after a `yield` is silently lost, since the request's commit happens before
  the generator is driven. Save the user's turn *before* `report stream()`; save the
  assistant's reply from the **client**, once it has the full text, with a normal awaited
  call - not from inside `stream`.
- Fetch the stream with `fetch("/function/ask", {"method": "POST", "headers":
  {"Content-Type": "application/json", "Authorization": "Bearer " + localStorage.getItem("jac_token")},
  "body": JSON.stringify({"chat_id": id, "question": q})})` - the function's own name and
  parameter names. A raw `fetch` does not add the login token the way a normal call does, so
  without that header a `def:protect` function answers 401 even while the user is logged in.
  Do not switch it to `def:pub` to get past the 401: a call without the token has no
  logged-in user, so it cannot save to or read that user's questions. A GET with the arguments in the URL, or any
  made-up path, 404s silently, so the reply never streams; `await ask(...)` as an RPC stub
  can't be used either - it awaits the whole response instead of reading it piece by piece.
- The SSE body is `data: "word "` per chunk (JSON-encoded), ending with `event: end` then
  `data: {}`. Read with `resp.body.getReader()`/`TextDecoder`, split decoded text on blank
  lines into frames (buffer a partial last frame across reads), and for each `data: ` line
  not inside an `event:` frame do `JSON.parse(line.slice(6))`, not the raw substring.
- Track accumulated text in a `pending`/`streaming` state var next to a busy indicator;
  clear both only once `done` and the message is reloaded. Reset this state when starting or
  switching conversations too, not just on send, or a stuck reply follows into the next one.
- A conversation should already exist and be open on first load - create one while loading
  the page if there are none, rather than leaving "+ New Chat" as the only way in.
