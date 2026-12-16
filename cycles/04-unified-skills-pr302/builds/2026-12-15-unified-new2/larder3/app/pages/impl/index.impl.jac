impl page -> JsxPage {
    has ingredients: list[IngredientView] = [];
    has recipes: list[RecipeSummary] = [];
    has meals: list[PlanEntry] = [];
    has loading: bool = True;
    has error: str = "";

    async def load {
        loading = True;
        error = "";
        try {
            ingredients = await list_ingredients();
            recipes = await list_recipes();
            meals = await list_plan();
        } except RemoteError as err {
            error = "Couldn't load your overview: " + str(err.detail);
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    return <section className="page">
        <div className="page-head">
            <div>
                <h1>Your kitchen</h1>
                <p
                    className="muted"
                >Keep recipes, see what a dish costs and what it contains, and plan the week.</p>
            </div>
        </div>
        {<ErrorBox message={error} retry={load} /> if error != "" else None}
        {<Spinner />
            if loading
            else <div className="stats">
                <Link to="/plan" className="stat card">
                    <span className="stat-num">{len(meals)}</span>
                    <span className="stat-label">meals planned this week · {money(
                            sum([m.cost for m in meals])
                        )}</span>
                </Link>
                <Link to="/recipes" className="stat card">
                    <span className="stat-num">{len(recipes)}</span>
                    <span className="stat-label">recipes</span>
                </Link>
                <Link to="/larder" className="stat card">
                    <span className="stat-num">{len(ingredients)}</span>
                    <span className="stat-label">ingredients in your larder</span>
                </Link>
            </div>}
        {<div className="card" style={{"marginTop": "1rem"}}>
            <h2>Cheapest per serving</h2>
            <ul className="list-plain">
                {[
                    <li key={r.id}>
                        <Link to={"/recipe/" + r.id}>{r.name}</Link>
                        <span className="muted">{money(r.cost_per_serving)} / serving</span>
                    </li>
                    for r in sorted(
                        recipes, key=lambda (x: RecipeSummary) -> float { x.cost_per_serving }
                    )[:5]
                ]}
            </ul>
        </div>
            if len(recipes) > 0
            else None}
    </section>;
}
