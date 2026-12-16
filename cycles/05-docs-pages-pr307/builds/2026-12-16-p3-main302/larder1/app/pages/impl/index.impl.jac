impl page -> JsxPage {
    has count: int = -1;
    has dishes: int = -1;
    has meals: int = -1;
    has week_cost: float = 0.0;
    has error: str = "";

    async def load {
        error = "";
        try {
            count = len(await list_ingredients());
            dishes = len(await list_recipes());
            plan = await get_week();
            meals = len(plan.entries);
            week_cost = plan.total_cost;
        } except RemoteError as e {
            error = e.detail;
        }
    }

    async can with entry {
        await load();
    }

    return <div className="page">
        <div className="page-head">
            <h1>Your larder</h1>
            <p
                className="muted"
            >Keep recipes, see what each dish costs and which allergens it holds, and plan the week.</p>
        </div>
        <ErrorBox message={error} onRetry={load} />
        <div className="tiles">
            <Link to="/ingredients" className="tile card">
                <div className="num">{"…" if count < 0 else str(count)}</div>
                <div>Ingredients</div>
            </Link>
            <Link to="/recipes" className="tile card">
                <div className="num">{"…" if dishes < 0 else str(dishes)}</div>
                <div>Recipes</div>
            </Link>
            <Link to="/week" className="tile card">
                <div className="num">{"…" if meals < 0 else str(meals)}</div>
                <div>
                    {"Meals this week" if meals < 0 else f"Meals this week · {money(week_cost)}"}
                </div>
            </Link>
            <Link to="/import" className="tile card">
                <div className="num">✦</div>
                <div>Import a recipe with AI</div>
            </Link>
        </div>
    </div>;
}
