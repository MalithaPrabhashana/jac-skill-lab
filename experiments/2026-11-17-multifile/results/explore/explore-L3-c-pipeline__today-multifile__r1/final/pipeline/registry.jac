import from pipeline.context { Context }

obj Stage {
    has name: str;

    def run(ctx: Context) -> Context {
        return ctx;
    }
}

glob stages: dict[str, Stage] = {};

def register(stage: Stage) {
    stages[stage.name] = stage;
}

def get_stage(name: str) -> Stage {
    return stages[name];
}
