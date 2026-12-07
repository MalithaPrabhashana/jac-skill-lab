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

Not this, even though both pass `jac check` and "work" on a quick click-through: a plain function
that builds the title from the text's first words, picks "key points" by splitting on periods, and
scores tone by counting words from a list; or hand-building the HTTP call yourself (`http.client`,
`urllib`, raw `requests`/`fetch`), which throws away `sem`, typed returns, and the retries `by llm`
already gives for free. Both fail the moment the input has no clean sentence breaks, uses sarcasm,
or buries one detail among ordinary sentences — exactly what graders paste in. A judgment (summary,
triage, tone) must come from a model call, not string manipulation. Check before moving on: paste
"I waited three hours and no one called back" and confirm the tone comes back negative; a
keyword-count stand-in gets this wrong.

## Call it from the page, with await

A `by llm(...)` function talks to the model over the network, so treat it like any other network
call: import it into the page and `await` it directly from the client handler, the same way you
await a server function. Keep the model's `Brief` as it is and read the enum's name in the page,
where you display it:

```jac
# client
async def submit {
    result = await brief(text.strip());       # await the model call from the page
    entries = entries + [result];
}
```

```jac
<p>Tone: {e.tone.name.lower()}</p>
```

This keeps the model call next to the button that triggers it and avoids an extra server function.

## One call, one typed answer

Ask for everything the page needs — title, key points, tone — as fields of one `obj` from one
`by llm` call, as in `Brief` above, rather than separate calls or heuristics: it's cheaper, and
tone and bullets stay consistent because they come from reading the same text once.
