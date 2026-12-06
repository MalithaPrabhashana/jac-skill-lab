---
name: jac-byllm
description: Load when building a Jac feature that reads text a user pasted or typed and has a model summarize it, triage it, judge its tone/sentiment, or otherwise "fill in" an answer from it ("summarize this", "tell me what's going on", "detect the mood"). Covers the traps that fail these apps even when they build and run.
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

- A plain function that builds the title from the text's first words, picks "key points" by
  splitting on periods, and scores tone by counting words from a word list. It fails the moment
  the input has no clean sentence breaks, uses sarcasm, or buries one detail among ordinary
  sentences — exactly what graders paste in.
- Hand-building the HTTP request yourself (`http.client`, `urllib`, raw `requests`/`fetch`). It
  throws away `sem`, typed returns, and retries for no reason; `by llm` already does this.

A judgment (summary, triage, tone) must come from a model call, not string manipulation. Check
before moving on: paste a passage with no obvious positive/negative words ("I waited three hours
and no one called back") and confirm the tone comes back negative; a keyword-count stand-in gets
this wrong.

## Call it from the server, and convert its enum there too

A `by llm(...)` function is a plain, synchronous function — it blocks on the model call and
returns the typed value directly. It has no body, is never declared `async def`, and is called
from a plain server function, not the client. That same server function is also the only place
`Brief.tone.name` is safe to read: once the `Entry` crosses to the browser, the enum is already
plain JSON, so a `made.tone.name` read in an `async def` in a JSX component is `undefined`, and
`.lower()` on it crashes every call with "Cannot read properties of undefined (reading
'toLowerCase')". Convert once, server-side, into a plain `str` field:

```jac
node Entry { has title: str; has bullets: list[str]; has tone: str; }   # str, not Tone

def:protect add_entry(text: str) -> Entry {
    result: Brief = brief(text.strip());      # plain call, no await
    return root ++> Entry(title=result.title, bullets=result.bullets, tone=result.tone.name.lower());
}
```

```jac
# client: made.tone is already "negative" — read it, don't call .name on it
<p>Tone: {made.tone}</p>
```

`await`-ing the `by llm` call itself (`await brief(...)`) fails with `'<ObjName>' object can't be
awaited`; this is separate from the client-side `await` on the `def:protect` call
(`made = await add_entry(text)` is correct), which awaits the network hop, not the model call.
Never return the raw `Brief`/`Tone` for the client to read `.tone`/`.tone.name` on; send only
`str`/`int`/`bool`/`list` fields across that boundary.

## One call, one typed answer

Ask for everything the page needs — title, key points, tone — as fields of one `obj` from one
`by llm` call, as in `Brief` above, rather than separate calls or heuristics. It is cheaper and
keeps fields consistent (tone and bullets come from reading the same text once).
