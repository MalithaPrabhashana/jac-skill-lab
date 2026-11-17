import from pipeline.context { Context }
import from pipeline.registry { get_stage }

def run_pipeline(stage_names: list[str], text: str) -> Context {
    ctx: Context = Context(text=text);
    for name in stage_names {
        stage = get_stage(name);
        ctx = stage.run(ctx);
    }
    return ctx;
}
