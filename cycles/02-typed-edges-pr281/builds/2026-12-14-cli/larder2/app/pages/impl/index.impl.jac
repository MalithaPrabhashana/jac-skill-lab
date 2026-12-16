impl page -> JsxPage {
    has stocked: int = -1;
    has cooked: int = -1;
    has meals: int = -1;
    has spend: float = 0.0;
    has problem: str = "";

    async can with entry {
        try {
            rows: list[IngredientRow] = await ingredients();
            stocked = len(rows);
            dishes: list[RecipeRow] = await recipes();
            cooked = len(dishes);
            plan: Week = await week_plan();
            meals = sum([len(d.entries) for d in plan.days]);
            spend = plan.total;
        } except RemoteError as err {
            problem = "Couldn't load your kitchen: " + err.detail;
        }
    }

    return <>
        <div className="page-head">
            <div>
                <h1>Your kitchen</h1>
                <p
                    className="sub"
                >Ingredients, recipes inside recipes, costs, allergens and the week ahead.</p>
            </div>
            <Link to="/paste" className="button">Paste a recipe with AI</Link>
        </div>
        <Notice text={problem} kind="error" />
        <div className="grid grid-2">
            <Link to="/ingredients" className="card">
                <h3>Larder</h3>
                <div className="stat">{"…" if stocked < 0 else str(stocked)}</div>
                <p className="muted">ingredients with prices and allergens</p>
            </Link>
            <Link to="/recipes" className="card">
                <h3>Recipes</h3>
                <div className="stat">{"…" if cooked < 0 else str(cooked)}</div>
                <p className="muted">with costs and allergens worked out however deep they go</p>
            </Link>
            <Link to="/plan" className="card">
                <h3>This week</h3>
                <div className="stat">{"…" if meals < 0 else str(meals)}</div>
                <p className="muted">meals planned</p>
            </Link>
            <Link to="/shopping" className="card">
                <h3>Shopping</h3>
                <div className="stat">{"…" if meals < 0 else money(spend)}</div>
                <p className="muted">for everything the week needs</p>
            </Link>
        </div>
        {<div className="card">
            <h2>Getting started</h2>
            <ol className="steps">
                <li><Link
                        to="/ingredients"
                    >Add ingredients</Link> with a unit, a price per unit and their allergens.</li>
                <li><Link
                        to="/recipes"
                    >Create recipes</Link> from ingredients and from other recipes, or <Link
                        to="/paste"
                    >paste one</Link> and let AI read it.</li>
                <li><Link to="/plan">Plan the week</Link>, then take the <Link
                        to="/shopping"
                    >shopping list</Link> with you.</li>
            </ol>
        </div>
            if cooked == 0
            else None}
    </>;
}
