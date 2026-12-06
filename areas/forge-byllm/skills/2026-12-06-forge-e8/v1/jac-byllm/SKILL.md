---
name: jac-byllm
description: Load when building a Jac feature that reads text a user pasted or typed and has a model summarize it, triage it, judge its tone/sentiment, or otherwise "fill in" an answer from it ("summarize this", "tell me what's going on", "detect the mood"). Covers the one trap that fails these apps even when they build and run.
---

# Making the AI feature real (jac 0.39)

The single biggest failure in these apps is not a syntax error: the app builds, serves, and
*looks* right, but the "AI" feature was never wired to a model at all.

## Write the real feature, not a stand-in

Write this:

```jac
import from jaclang.byllm.lib { Model }

glob llm = Model(model_name="gpt-4o-mini");

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }
sem Tone.NEGATIVE = "A bad or frustrated feeling, even if the text uses no negative words.";
sem Tone.NEUTRAL = "Purely factual, with no clear positive or negative feeling.";

obj Brief { has title: str; has bullets: list[str]; has tone: Tone; }
sem Brief.title = "A short, specific title naming the actual topic, five words or fewer.";
sem Brief.bullets = "Three key points, each a specific detail from the text, not a generic summary.";

def brief(text: str) -> Brief by llm(temperature=0.2);
sem brief = "Read pasted text and produce a short brief of it.";
```

Not this, even though both pass `jac check` and both "work" on a quick click-through:

- A plain function that builds the title from the text's first words or first sentence, picks
  "key points" by splitting on periods, and scores tone by counting words from a
  positive/negative word list. It fails the moment the input has no clean sentence breaks, uses
  sarcasm or understatement, or buries one detail that matters among ordinary sentences — exactly
  what graders paste in.
- Hand-building the HTTP request to the model yourself (`http.client`, `urllib`, raw
  `requests`/`fetch` to `/chat/completions`). It throws away `sem`, typed returns, and retries for
  no reason; `by llm` already does this.

If the request asks you to summarize, triage, judge tone/sentiment, or otherwise read free text
and produce a judgment, that judgment must come from a model call, not from string manipulation.
Check it before moving on: paste in a passage with no obvious positive/negative words ("I waited
three hours and no one called back") and confirm the tone comes back negative; a keyword-count
stand-in gets this wrong.

## `by llm` functions are not async

A `by llm(...)` function is a plain, synchronous function — it blocks on the model call and
returns the typed value directly. It has no body and is never declared `async def`.

Write this:

```jac
def add_entry(text: str) -> Brief {
    result: Brief = brief(text.strip());      # plain call, no await
    return root ++> Entry(title=result.title, bullets=result.bullets, tone=result.tone.name.lower());
}
```

Not this:

```jac
async def add_entry(text: str) -> Brief {
    result: Brief = await brief(text.strip());   # crashes every call
    ...
}
```

`await`-ing a `by llm` call fails every request with `'<ObjName>' object can't be awaited` — the
function already returned its answer; there is nothing to await. This is separate from the
client-side `await` you use to call a `def:pub`/`def:protect` endpoint from the browser
(`result = await add_entry(text)` in the JSX component is correct); that `await` is about the
network hop to the server, not about the `by llm` call happening inside it.

## One call, one typed answer

Ask for everything the page needs — title, key points, tone — as fields of one `obj` returned by
one `by llm` call, as in `Brief` above, rather than three separate calls or heuristics. It is
cheaper and keeps the fields consistent (tone and bullets come from reading the same text once).
