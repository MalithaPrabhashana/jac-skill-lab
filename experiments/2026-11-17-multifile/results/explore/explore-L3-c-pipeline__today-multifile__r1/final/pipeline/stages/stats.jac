import from pipeline.context { Context }
import from pipeline.registry { Stage, register }

obj StatsStage(Stage) {
    override def run(ctx: Context) -> Context {
        ctx.results["token_count"] = len(ctx.tokens);
        ctx.results["unique_count"] = len(set(ctx.tokens));
        return ctx;
    }
}

with entry {
    register(StatsStage(name="stats"));
}
