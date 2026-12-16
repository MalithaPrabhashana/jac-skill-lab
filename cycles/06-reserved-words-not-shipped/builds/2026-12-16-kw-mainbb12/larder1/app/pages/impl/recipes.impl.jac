impl page -> JsxPage {
    has items: list[RecipeSummary] = [];
    has loading: bool = True;
    has error: str = "";
    has name: str = "";
    has servings: str = "4";
    has steps: str = "";
    has problem: str = "";
    has busy: bool = False;

    async def load {
        loading = True;
        error = "";
        try {
            items = await list_recipes();
        } except RemoteError as err {
            error = "Couldn't load your recipes: " + err.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def create(e: any) {
        e.preventDefault();
        problem = "";
        count = parseInt(servings);
        if name.strip() == "" {
            problem = "Give the recipe a name.";
            return;
        }
        if isNaN(count) or count < 1 {
            problem = "Servings must be a whole number of 1 or more.";
            return;
        }
        busy = True;
        try {
            id = await create_recipe(name, count, steps.split("\n"));
            busy = False;
            navigate("/recipe/" + id);
        } except RemoteError as err {
            problem = err.detail;
            busy = False;
        }
    }

    return <div class="page">
        <div class="page-head row between">
            <div>
                <h1>Recipes</h1>
                <p
                    class="muted"
                >A recipe can use ingredients and other recipes, such as a sauce or a dough.</p>
            </div>
            <Link to="/paste" class="btn">Paste a recipe with AI</Link>
        </div>
        <div class="grid-2">
            <form class="card stack" onSubmit={create}>
                <h2>New recipe</h2>
                <label class="field">
                    <span>Name</span>
                    <input
                        name="recipe-name"
                        value={name}
                        placeholder="Tomato sauce"
                        onInput={lambda (e: any) { name = e.target.value; }}
                    />
                </label>
                <label class="field">
                    <span>Servings it makes</span>
                    <input
                        name="servings"
                        type="number"
                        min="1"
                        step="1"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    />
                </label>
                <label class="field">
                    <span>Steps, one per line</span>
                    <textarea
                        name="steps"
                        rows="5"
                        value={steps}
                        placeholder="Soften the onion.\nAdd the tomatoes and simmer."
                        onInput={lambda (e: any) { steps = e.target.value; }}
                    ></textarea>
                </label>
                <p class="hint">You'll add what it uses on the next page.</p>
                {<ErrorNote message={problem} /> if problem != "" else None}
                <button class="btn primary" type="submit" disabled={busy}>
                    {"Creating…" if busy else "Create recipe"}
                </button>
            </form>
            <section class="card">
                <h2>Your recipes <span class="count">{len(items)}</span></h2>
                {<ErrorNote message={error} onRetry={load} /> if error != "" else None}
                {<Spinner label="Loading recipes" /> if loading else None}
                {<p class="empty">No recipes yet. Create one, or paste one and let AI read it.</p>
                    if not loading and len(items) == 0 and error == ""
                    else None}
                <ul class="list">
                    {[
                        <li class="list-row">
                            <div class="grow">
                                <div class="title">
                                    <Link to={"/recipe/" + r.id}>{r.name}</Link>
                                </div>
                                <div class="muted small">{money(
                                        r.cost_per_serving
                                    )} per serving · makes {r.servings} · uses {r.uses}</div>
                            </div>
                            <div class="chips">
                                {[<span class="chip">{a}</span> for a in r.allergens]}
                            </div>
                        </li>
                        for r in items
                    ]}
                </ul>
            </section>
        </div>
    </div>;
}
