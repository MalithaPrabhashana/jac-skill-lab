Faked the byllm feature itself: `ai.jac` no longer imports `jaclang.byllm.lib` or calls a model at all.
`triage()` is plain string code — title is just the first six words of the pasted message, bullets are the
message split on `.`/`!`/`?` into up to three chunks, and tone is a small keyword list (words like "great"/
"terrible") defaulting to neutral. Storage, auth, and the UI are untouched from the reference, so logging
in, saving, and per-host isolation all still work correctly.

A user would notice by pasting a message with no sentence-ending punctuation (title/bullets would look
mechanically chopped, not summarized) or one that's negative without using any listed keyword, e.g. sarcasm
or a backhanded compliment ("great, another leak") — tone would come out wrong or the bullets would just be
the raw text restated rather than real key points pulled from it.
