impl page -> JsxPage {
    has recipes: list[RecipeCard] = [];
    has loading: bool = True;
    has load_error: str = "";
    has name: str = "";
    has servings: str = "4";
    has steps: str = "";
    has form_error: str = "";
    has saving: bool = False;
    has query: str = "";

    shown = [r for r in recipes if query.strip().lower() in r.name.lower()];

    async def load {
        loading = True;
        load_error = "";
        try {
            recipes = await list_recipes();
        } except RemoteError as err {
            load_error = err.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def create(e: any) {
        e.preventDefault();
        count = parse_number(servings);
        if name.strip() == "" {
            form_error = "Give the recipe a name.";
            return;
        }
        if count < 1.0 or count != float(int(count)) {
            form_error = "Servings must be a whole number, 1 or more.";
            return;
        }
        saving = True;
        form_error = "";
        try {
            result: Saved = await create_recipe(name, int(count), steps.split("\n"));
            if result.ok {
                navigate("/recipe/" + result.id);
            } else {
                form_error = result.message;
            }
        } except RemoteError as err {
            form_error = err.detail;
        }
        saving = False;
    }

    return <section class="page">
        <header class="page-head">
            <div>
                <h1>Recipes</h1>
                <p
                    class="muted"
                >What each dish costs per serving, and every allergen in it, however deep it goes.</p>
            </div>
            <div class="actions"><Link to="/paste" class="btn">Paste a recipe with AI</Link></div>
        </header>
        <div class="split-wide">
            <div class="card">
                {<Spinner label="Loading your recipes…" />
                    if loading
                    else (
                        <ErrorNote message={load_error} retry={load} />
                            if load_error != ""
                            else (
                                <Empty
                                    title="No recipes yet."
                                    hint="Start one with the form, or paste one and let AI read it."
                                />
                                    if len(recipes) == 0
                                    else <div class="stack">
                                        <label class="field">
                                            <span class="sr-only">Find a recipe</span>
                                            <input
                                                type="search"
                                                placeholder={"Find among " + str(len(recipes)) + " recipes"}
                                                value={query}
                                                onInput={lambda (e: any) { query = e.target.value; }}
                                            />
                                        </label>
                                        <div class="recipe-grid">
                                            {[
                                                <Link
                                                    to={"/recipe/" + r.id}
                                                    class="card recipe-card"
                                                >
                                                    <h3>{r.name}</h3>
                                                    <div class="card-meta">
                                                        <span>
                                                            {str(r.servings)
                                                                + (
                                                                    " serving"
                                                                        if r.servings == 1
                                                                        else " servings"
                                                                )}
                                                        </span>
                                                        <span><strong>
                                                                {money(r.cost_per_serving)}
                                                            </strong> / serving</span>
                                                    </div>
                                                    <Chips
                                                        names={r.allergens}
                                                        none_text="No listed allergens"
                                                    />
                                                </Link>
                                                for r in shown
                                            ]}
                                        </div>
                                        {<p class="muted">No recipe matches “{query}”.</p>
                                            if len(shown) == 0
                                            else None}
                                    </div>
                            )
                    )}
            </div>
            <form class="card stack" onSubmit={create} aria-label="New recipe">
                <h2>New recipe</h2>
                <label class="field">
                    <span>Name</span>
                    <input
                        name="name"
                        placeholder="Tomato sauce"
                        value={name}
                        onInput={lambda (e: any) { name = e.target.value; }}
                    />
                </label>
                <label class="field">
                    <span>Servings it makes</span>
                    <input
                        name="servings"
                        inputmode="numeric"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    />
                </label>
                <label class="field">
                    <span>Steps</span>
                    <textarea
                        name="steps"
                        placeholder="One step per line\nSoften the onion\nAdd the tomatoes"
                        value={steps}
                        onInput={lambda (e: any) { steps = e.target.value; }}
                    ></textarea>
                    <span
                        class="hint"
                    >You add the ingredients and recipes it uses on the next page.</span>
                </label>
                {<Notice message={form_error} tone="bad" /> if form_error != "" else None}
                <button type="submit" class="btn primary" disabled={saving}>
                    {"Creating…" if saving else "Create recipe"}
                </button>
            </form>
        </div>
    </section>;
}
