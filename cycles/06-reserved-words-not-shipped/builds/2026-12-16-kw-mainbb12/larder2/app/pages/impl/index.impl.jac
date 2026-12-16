impl Stat(to: str, label: str, value: str, note: str) -> JsxElement {
    return <Link to={to} className="card" style={{"textDecoration": "none", "color": "inherit"}}>
        <div className="muted small">{label}</div>
        <div className="big">{value}</div>
        <div className="muted small">{note}</div>
    </Link>;
}

impl page -> JsxPage {
    has ingredients: int = 0;
    has recipes: int = 0;
    has meals: int = 0;
    has week_cost: float = 0.0;
    has loading: bool = True;
    has error: str = "";

    async def load {
        loading = True;
        error = "";
        try {
            ingredients = len(await list_ingredients());
            recipes = len(await list_recipes());
            plan = await get_plan();
            meals = len(plan);
            week_cost = sum([p.cost for p in plan]);
        } except RemoteError as e {
            error = "Couldn't load your kitchen: " + e.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    return <section>
        <div className="page-head">
            <div>
                <h1>Your kitchen</h1>
                <p>Keep recipes, know what they cost and what they contain, and plan the week.</p>
            </div>
        </div>
        <ErrorNote message={error} onRetry={load} />
        {<Loading />
            if loading
            else <div className="grid three">
                <Stat to="/larder" label="Larder" value={str(ingredients)} note="ingredients" />
                <Stat
                    to="/recipes"
                    label="Recipes"
                    value={str(recipes)}
                    note="recipes, sauces and doughs"
                />
                <Stat to="/plan" label="This week" value={str(meals)} note="meals planned" />
                <Stat
                    to="/shopping"
                    label="Shopping list"
                    value={money(week_cost)}
                    note="for the week"
                />
                <Stat to="/import" label="Import" value="AI" note="paste a recipe to save it" />
            </div>}
    </section>;
}
