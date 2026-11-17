"""Registry of pipeline stages by name.

Each stage module registers its own stage object here on import, so the
runner only ever looks stages up by name and never has to know the full
list of stage files.
"""

import from pipeline.context { Context }

obj Stage {
    has name: str;

    def run(ctx: Context) -> Context {
        return ctx;
    }
}

glob _stages: dict[str, Stage] = {};

def register(stage: Stage) -> bool {
    _stages[stage.name] = stage;
    return True;
}

def get_stage(name: str) -> Stage {
    return _stages[name];
}
