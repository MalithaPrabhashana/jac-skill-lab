impl page -> JsxPage {
    has items: list[IngredientView] = [];
    has loading: bool = True;
    has problem: str = "";

    async def load {
        loading = True;
        problem = "";
        try {
            items = await list_ingredients();
        } except RemoteError as err {
            problem = err.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    return <section>
        <h1>Your kitchen</h1>
        <ErrorBox message={problem} onRetry={load} />
        {<Spinner /> if loading else None}
        <div className="grid">
            <Link to="/larder" className="card link">
                <h2>Larder</h2>
                <p className="muted">{plural(len(items), "ingredient")}</p>
            </Link>
            <Link to="/recipes" className="card link">
                <h2>Recipes</h2>
                <p className="muted">Dishes, sauces and doughs, inside each other.</p>
            </Link>
            <Link to="/import" className="card link">
                <h2>Import with AI</h2>
                <p className="muted">Paste a recipe and review it before saving.</p>
            </Link>
            <Link to="/plan" className="card link">
                <h2>Week plan</h2>
                <p className="muted">Put recipes on days, then shop for them.</p>
            </Link>
        </div>
    </section>;
}
