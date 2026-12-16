impl page -> JsxPage {
    has info: Overview | None = None;
    has load_error: str = "";

    async def load {
        load_error = "";
        try {
            info = await overview();
        } except RemoteError as err {
            load_error = "Could not load your summary: " + err.detail;
        }
    }

    async can with entry {
        await load();
    }

    tiles = [
        ["/larder", "Larder", "Ingredients with their unit, price and allergens."],
        ["/recipes", "Recipes", "Dishes built from ingredients and from other recipes."],
        ["/paste", "Paste a recipe", "Let AI turn recipe text into a recipe you can review."],
        ["/plan", "Week plan", "Put recipes on the days of the week."],
        ["/shopping", "Shopping list", "Everything the week needs, added up, with its cost."],
    ];
    return <section className="page">
        <div className="page-head">
            <h1>Welcome to Larder</h1>
            <p
                className="muted"
            >Keep your recipes, know what each dish costs and what is in it, and shop for the week.</p>
        </div>
        <Notice message={load_error} onRetry={load} />
        {<div className="card stats">
            <div className="stat">
                <span className="muted">Ingredients</span>
                <strong>{info.ingredients}</strong>
            </div>
            <div className="stat">
                <span className="muted">Recipes</span>
                <strong>{info.recipes}</strong>
            </div>
            <div className="stat">
                <span className="muted">Meals this week</span>
                <strong>{info.meals}</strong>
            </div>
            <div className="stat">
                <span className="muted">Week's cost</span>
                <strong>{money(info.week_cost)}</strong>
            </div>
        </div>
            if info is not None
            else <Loading />}
        <div className="tiles">
            {[
                <Link key={t[0]} to={t[0]} className="card tile">
                    <h2>{t[1]}</h2>
                    <p className="muted">{t[2]}</p>
                </Link>
                for t in tiles
            ]}
        </div>
    </section>;
}
