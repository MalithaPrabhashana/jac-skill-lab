import from pipeline.context { Context }
import from pipeline.registry { Stage, register }

obj TokenizeStage(Stage) {
    override def run(ctx: Context) -> Context {
        words: list[str] = ctx.text.lower().split();
        cleaned: list[str] = [];
        for w in words {
            token: str = "";
            for ch in w {
                if ch.isalnum() {
                    token += ch;
                }
            }
            if token {
                cleaned.append(token);
            }
        }
        ctx.tokens = cleaned;
        return ctx;
    }
}

with entry {
    register(TokenizeStage(name="tokenize"));
}
