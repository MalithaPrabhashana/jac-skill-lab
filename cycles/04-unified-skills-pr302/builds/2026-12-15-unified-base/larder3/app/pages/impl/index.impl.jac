impl page -> JsxPage {
    has count: int = -1;
    has recipe_count: int = -1;
    has error: str = "";
    has week_cost: float = -1.0;
    has week_meals: int = 0;

    async def load {
        error = "";
        try {
            count = len(await list_ingredients());
            recipe_count = len(await list_recipes());
            plan = await get_plan();
            week_meals = len(plan);
            week_cost = sum([m.cost for m in plan]);
        } except RemoteError as e {
            error = problem(e);
        }
    }

    async can with entry {
        await load();
    }

    return <div className="stack-lg">
        <div className="hero card">
            <h1>Welcome to your larder</h1>
            <p
                className="muted"
            >Keep ingredients and recipes, see what each dish costs and which allergens it holds, plan the week and get one shopping list.</p>
        </div>
        <ErrorBox message={error} onRetry={load} />
        <div className="tiles">
            <Link to="/larder" className="tile card">
                <span className="tile-num">{("…" if count < 0 else str(count))}</span>
                <span>ingredients in the larder</span>
            </Link>
            <Link to="/recipes" className="tile card">
                <span className="tile-num">{("…" if recipe_count < 0 else str(recipe_count))}</span>
                <span>recipes</span>
            </Link>
            <Link to="/plan" className="tile card">
                <span className="tile-num">{("…" if week_cost < 0 else money(week_cost))}</span>
                <span>{week_meals} meal{("" if week_meals == 1 else "s")} planned this week</span>
            </Link>
            <Link to="/import" className="tile card">
                <span className="tile-num">✨</span>
                <span>Paste a recipe and let AI read it</span>
            </Link>
        </div>
    </div>;
}
