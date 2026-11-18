"""Runs a named sequence of stages over a text, via the registry."""

import from pipeline.context { Context }
import from pipeline.registry { get_stage }

def run_pipeline(text: str, stage_names: list[str]) -> Context {
    ctx = Context(text=text);
    for name in stage_names {
        stage = get_stage(name);
        ctx = stage.run(ctx);
    }
    return ctx;
}
