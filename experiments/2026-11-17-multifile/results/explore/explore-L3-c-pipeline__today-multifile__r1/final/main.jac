import from pipeline { Context, run_pipeline }
import from io.readers { split_documents }

glob SAMPLE_TEXT: str = """
Jac is a programming language built on top of Python.
It adds graph based data structures and scale-agnostic programming.

The pipeline processes text through a series of stages.
Each stage can tokenize, filter, or compute statistics on the tokens.

Stop words like the, a, and, or, of, in, and on are removed by the filter stage.
""";

with entry:__main__ {
    documents: list[str] = split_documents(SAMPLE_TEXT);
    stage_names: list[str] = ["tokenize", "filter", "stats"];

    for (i, doc) in enumerate(documents) {
        ctx: Context = run_pipeline(stage_names, doc);
        print(f"Document {i + 1}: {doc}");
        print(f"  stats: {ctx.results}");
    }
}
