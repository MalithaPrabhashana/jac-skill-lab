Rewrote `ai.jac` so `digest()` is plain string-matching code with no LLM call at all: the
subject is just the message's first six words, the "points" are the raw sentences split on
punctuation, and mood comes from a fixed list of positive/negative keywords. There is no model,
no `byllm`, and no API key use anywhere; everything else (store.jac, pages, auth) is untouched.

A user would notice by writing feedback with no obvious keyword and implicit sentiment
("Waited twenty minutes and the box showed up crushed again") and seeing it come back neutral,
or by writing a long rambling message and seeing the subject be an arbitrary truncation rather
than a real summary, or the points be verbatim raw sentences instead of distilled points.
