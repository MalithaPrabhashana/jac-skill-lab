"""Splits the document text into lowercase tokens."""

import from pipeline.context { Context }
import from pipeline.registry { Stage, register }

obj TokenizeStage(Stage) {
    def run(ctx: Context) -> Context {
        ctx.tokens = ctx.text.lower().split();
        return ctx;
    }
}

glob _registered_tokenize: bool = register(TokenizeStage(name="tokenize"));
