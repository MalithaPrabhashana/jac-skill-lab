impl page -> JsxPage {
    has items: list[RecipeSummary] = [];
    has loading: bool = True;
    has load_error: str = "";
    has name: str = "";
    has servings: str = "4";
    has form_error: str = "";
    has saving: bool = False;
    has query: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            items = await list_recipes();
        } except RemoteError as problem {
            load_error = "Couldn't load your recipes: " + problem.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def create(e: any) {
        e.preventDefault();
        form_error = "";
        count = parseInt(servings);
        if isNaN(count) {
            form_error = "Enter how many servings it makes.";
            return;
        }
        saving = True;
        try {
            done: Outcome = await save_recipe("", RecipeInput(name=name, servings=count, steps=[]));
            if done.ok {
                saving = False;
                navigate("/recipe/" + done.id);
                return;
            }
            form_error = done.error;
        } except RemoteError as problem {
            form_error = "Couldn't save: " + problem.detail;
        }
        saving = False;
    }

    needle = query.strip().lower();
    shown = [r for r in items if needle == "" or needle in r.name.lower()];

    return <div className="page">
        <header className="page-head">
            <div>
                <h1>Recipes</h1>
                <p
                    className="muted"
                >A recipe can use ingredients and other recipes, as deep as you like.</p>
            </div>
            <Link to="/import" className="btn">✦ Import with AI</Link>
        </header>
        <div className="split">
            <section className="card form-card" aria-labelledby="new-recipe">
                <h2 id="new-recipe">New recipe</h2>
                <form className="stack" onSubmit={create}>
                    <label className="field">
                        <span>Name</span>
                        <input
                            value={name}
                            placeholder="Tomato sauce"
                            onInput={lambda (e: any) { name = e.target.value; }}
                        />
                    </label>
                    <label className="field">
                        <span>Servings it makes</span>
                        <input
                            type="number"
                            min="1"
                            value={servings}
                            onInput={lambda (e: any) { servings = e.target.value; }}
                        />
                    </label>
                    {<p className="form-error" role="alert">{form_error}</p>
                        if form_error != ""
                        else None}
                    <button type="submit" className="btn btn-primary" disabled={saving}>
                        {"Creating…" if saving else "Create and add what it uses"}
                    </button>
                </form>
            </section>
            <section className="stack" aria-label="Your recipes">
                <div className="list-head">
                    <h2>{len(items)} {"recipe" if len(items) == 1 else "recipes"}</h2>
                    <input
                        className="search"
                        type="search"
                        placeholder="Search"
                        aria-label="Search recipes"
                        value={query}
                        onInput={lambda (e: any) { query = e.target.value; }}
                    />
                </div>
                <ErrorNote message={load_error} onRetry={load} />
                {<Spinner label="Loading your recipes…" /> if loading and len(items) == 0 else None}
                {<div className="card">
                    <EmptyState title="No recipes yet.">
                        <p
                            className="muted"
                        >Create one here, or paste one into Import and let AI fill it in.</p>
                    </EmptyState>
                </div>
                    if not loading and load_error == "" and len(items) == 0
                    else None}
                <div className="recipe-grid">
                    {[
                        <Link key={r.id} to={"/recipe/" + r.id} className="card recipe-card">
                            <h3>{r.name}</h3>
                            <div className="recipe-meta">
                                <span><strong>{money(r.cost_per_serving)}</strong> / serving</span>
                                <span>{r.servings} {"serving"
                                        if r.servings == 1
                                        else "servings"}</span>
                                {<span className="badge badge-accent">used in {r.used_by}</span>
                                    if r.used_by > 0
                                    else None}
                            </div>
                            <AllergenChips items={r.allergens} empty="No listed allergens" />
                        </Link>
                        for r in shown
                    ]}
                </div>
                {<p className="muted">No recipe matches “{query}”.</p>
                    if len(items) > 0 and len(shown) == 0
                    else None}
            </section>
        </div>
    </div>;
}
