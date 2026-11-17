"""Counts total tokens and unique tokens."""

import from pipeline.context { Context }
import from pipeline.registry { Stage, register }

obj StatsStage(Stage) {
    def run(ctx: Context) -> Context {
        ctx.results["token_count"] = len(ctx.tokens);
        ctx.results["unique_count"] = len(set(ctx.tokens));
        return ctx;
    }
}

glob _registered_stats: bool = register(StatsStage(name="stats"));
