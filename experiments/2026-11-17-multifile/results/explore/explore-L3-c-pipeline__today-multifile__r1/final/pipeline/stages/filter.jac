import from pipeline.context { Context }
import from pipeline.registry { Stage, register }

glob STOP_WORDS: list[str] = [
    "the", "a", "an", "and", "or", "but", "is", "are", "of",
    "in", "on", "to", "for", "with", "this", "that", "like"
];

obj FilterStage(Stage) {
    override def run(ctx: Context) -> Context {
        filtered: list[str] = [];
        for tok in ctx.tokens {
            if tok not in STOP_WORDS {
                filtered.append(tok);
            }
        }
        ctx.tokens = filtered;
        return ctx;
    }
}

with entry {
    register(FilterStage(name="filter"));
}
