"""Drops common stop words from the token list."""

import from pipeline.context { Context }
import from pipeline.registry { Stage, register }

glob STOP_WORDS: list[str] = [
    "a", "an", "the", "and", "or", "but", "is", "are", "was", "were",
    "to", "of", "in", "on", "for", "with", "as", "by", "at", "it",
    "this", "that", "be", "from", "its"
];

obj FilterStage(Stage) {
    def run(ctx: Context) -> Context {
        ctx.tokens = [t for t in ctx.tokens if t not in STOP_WORDS];
        return ctx;
    }
}

glob _registered_filter: bool = register(FilterStage(name="filter"));
