"""Runs the tokenize -> filter -> stats pipeline over a few documents."""

import from io.readers { split_documents }
import from pipeline { run_pipeline }

glob SAMPLE_TEXT: str = """
The quick brown fox jumps over the lazy dog.
The dog was not amused by the fox at all.

Jac is a language for writing pluggable pipelines.
A pipeline is a list of stages that run in order on a shared context.

Stop words are common words like the, a, and, or, is.
This stage removes them before the stats stage counts tokens.
""";

with entry:__main__ {
    documents = split_documents(SAMPLE_TEXT);
    for (i, doc) in enumerate(documents) {
        ctx = run_pipeline(doc, ["tokenize", "filter", "stats"]);
        print(f"Document {i + 1}: {ctx.results}");
    }
}
