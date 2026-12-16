impl page -> JsxPage {
    has cards: list[RecipeCard] = [];
    has loading: bool = True;
    has load_error: str = "";
    has name: str = "";
    has servings: str = "4";
    has saving: bool = False;
    has form_error: str = "";
    has filter_text: str = "";

    needle = filter_text.strip().lower();
    shown = [c for c in cards if needle == "" or needle in c.name.lower()];

    async def load {
        loading = True;
        load_error = "";
        try {
            cards = await list_recipes();
        } except RemoteError as err {
            load_error = err.detail or "Couldn't load your recipes.";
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
        if name.strip() == "" {
            form_error = "Give the recipe a name.";
            return;
        }
        if isNaN(count) or count < 1 {
            form_error = "Servings must be 1 or more.";
            return;
        }
        saving = True;
        try {
            made = await create_recipe(RecipeForm(name=name, servings=count, steps=[]));
            navigate("/recipe/" + made.id);
        } except RemoteError as err {
            form_error = err.detail or "Couldn't create the recipe.";
        }
        saving = False;
    }

    return <section className="page">
        <div className="page-head">
            <div>
                <h1>Recipes</h1>
                <p
                    className="muted"
                >What each dish costs per serving and the allergens it carries, however deep its recipes go.</p>
            </div>
            <Link to="/paste" className="btn">Paste a recipe</Link>
        </div>
        <div className="split">
            <form className="card stack" onSubmit={create} aria-label="New recipe">
                <h2>New recipe</h2>
                <label className="field">
                    <span>Name</span>
                    <input
                        value={name}
                        onChange={lambda (e: any) { name = e.target.value; }}
                        placeholder="e.g. Tomato sauce"
                    />
                </label>
                <label className="field">
                    <span>Servings it makes</span>
                    <input
                        type="number"
                        min="1"
                        step="1"
                        inputMode="numeric"
                        value={servings}
                        onChange={lambda (e: any) { servings = e.target.value; }}
                    />
                </label>
                {<div className="state problem" role="alert">
                    <span className="problem-text">{form_error}</span>
                </div>
                    if form_error != ""
                    else None}
                <button type="submit" className="btn primary" disabled={saving}>
                    {"Creating…" if saving else "Create recipe"}
                </button>
                <p
                    className="muted small"
                >You'll add its ingredients, sub-recipes and steps next.</p>
            </form>
            <div className="stack">
                {<input
                    className="search"
                    type="search"
                    placeholder="Filter recipes"
                    aria-label="Filter recipes"
                    value={filter_text}
                    onChange={lambda (e: any) { filter_text = e.target.value; }}
                />
                    if len(cards) > 0
                    else None}
                {<Loading label="Loading your recipes…" /> if loading and len(cards) == 0 else None}
                {<Problem message={load_error} retry={load} /> if load_error != "" else None}
                {<Empty>
                    <p><strong>No recipes yet.</strong></p>
                    <p
                    >Create one with the form, or paste one from anywhere and let AI read it. Recipes use ingredients from your <Link
                            to="/larder"
                        >larder</Link>, and other recipes too.</p>
                </Empty>
                    if not loading and load_error == "" and len(cards) == 0
                    else None}
                {<div className="grid-cards">
                    {[
                        <Link key={c.id} to={"/recipe/" + c.id} className="card recipe-card">
                            <div className="row-title">{c.name}</div>
                            <div className="stat-row">
                                <div className="stat">
                                    <span className="stat-label">Per serving</span>
                                    <span className="stat-value">{money(c.cost_per_serving)}</span>
                                </div>
                                <div className="stat">
                                    <span className="stat-label">Serves</span>
                                    <span className="stat-value">{c.servings}</span>
                                </div>
                            </div>
                            <div className="chips">
                                {[
                                    <span key={a} className="chip allergen">{a}</span>
                                    for a in c.allergens
                                ]}
                                {<span className="chip">no allergens</span>
                                    if len(c.allergens) == 0 and c.uses > 0
                                    else None}
                                {<span className="chip">nothing added yet</span>
                                    if c.uses == 0
                                    else None}
                            </div>
                        </Link>
                        for c in shown
                    ]}
                </div>
                    if len(shown) > 0
                    else None}
            </div>
        </div>
    </section>;
}
