impl page -> JsxPage {
    has count: int = 0;
    has recipes: list[RecipeSummary] = [];
    has loading: bool = True;
    has error: str = "";

    async def load {
        loading = True;
        error = "";
        try {
            items = await list_ingredients();
            count = len(items);
            recipes = await list_recipes();
        } except RemoteError as problem {
            error = "Couldn't load your kitchen: " + problem.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    return <div className="page">
        <header className="page-head">
            <div>
                <h1>Your kitchen</h1>
                <p
                    className="muted"
                >Keep ingredients and recipes, cost every dish, plan the week.</p>
            </div>
            <Link to="/import" className="btn btn-primary">✦ Import a recipe</Link>
        </header>
        <ErrorNote message={error} onRetry={load} />
        <div className="tiles">
            <Link to="/larder" className="tile">
                <span className="tile-num">{"…" if loading else str(count)}</span>
                <span className="tile-label">ingredients in your larder</span>
            </Link>
            <Link to="/recipes" className="tile">
                <span className="tile-num">{"…" if loading else str(len(recipes))}</span>
                <span className="tile-label">recipes</span>
            </Link>
            <Link to="/plan" className="tile">
                <span className="tile-num">7</span>
                <span className="tile-label">days to plan</span>
            </Link>
            <Link to="/shopping" className="tile">
                <span className="tile-num">🛒</span>
                <span className="tile-label">this week's shopping list</span>
            </Link>
        </div>
        {<section className="stack">
            <h2>Recipes</h2>
            <div className="recipe-grid">
                {[
                    <Link key={r.id} to={"/recipe/" + r.id} className="card recipe-card">
                        <h3>{r.name}</h3>
                        <div className="recipe-meta">
                            <span><strong>{money(r.cost_per_serving)}</strong> / serving</span>
                        </div>
                        <AllergenChips items={r.allergens} empty="No listed allergens" />
                    </Link>
                    for r in recipes[:6]
                ]}
            </div>
        </section>
            if len(recipes) > 0
            else None}
    </div>;
}
