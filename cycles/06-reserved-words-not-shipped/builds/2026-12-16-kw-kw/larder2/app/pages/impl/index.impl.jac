impl page -> JsxPage {
    has cards: list[RecipeCard] = [];
    has loading: bool = True;
    has load_error: str = "";
    has query: str = "";
    has name: str = "";
    has servings_text: str = "4";
    has busy: bool = False;
    has form_error: str = "";

    async def load {
        loading = True;
        try {
            cards = await list_recipes();
            load_error = "";
        } except RemoteError as err {
            load_error = error_text(err, "load your recipes");
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def create(e: any) {
        e.preventDefault();
        form_error = "";
        servings = int(float(servings_text)) if servings_text.strip() != "" else 0;
        busy = True;
        try {
            done = await create_recipe(name, servings, []);
            if done.ok {
                navigate("/recipe/" + done.id);
            } else {
                form_error = done.message;
            }
        } except RemoteError as err {
            form_error = error_text(err, "create the recipe");
        }
        busy = False;
    }

    needle = query.strip().lower();
    shown = [c for c in cards if needle == "" or needle in c.name.lower()];

    return <div>
        <div className="page-head">
            <div>
                <h1>Recipes</h1>
                <p>Every dish you cook, what a serving costs and what's in it.</p>
            </div>
            <Link to="/import" className="button secondary">Import with AI</Link>
        </div>
        <div className="stack">
            <form className="card row" onSubmit={create} aria-label="New recipe">
                <label style={{"flex": "2 1 220px"}}>New recipe
                    <input
                        value={name}
                        placeholder="e.g. Béchamel sauce"
                        onInput={lambda (e: any) { name = e.target.value; }}
                    /></label>
                <label style={{"flex": "0 1 120px"}}>Servings
                    <input
                        type="number"
                        min="1"
                        step="1"
                        value={servings_text}
                        onInput={lambda (e: any) { servings_text = e.target.value; }}
                    /></label>
                <button type="submit" disabled={busy} style={{"alignSelf": "flex-end"}}>
                    {"Creating…" if busy else "Create recipe"}
                </button>
                <div style={{"flexBasis": "100%"}}><Notice kind="error" text={form_error} /></div>
            </form>
            <Notice kind="error" text={load_error} retry={load} />
            {<Loading text="Loading your recipes…" />
                if loading and len(cards) == 0
                else (
                    <div
                        className="card empty"
                    >No recipes yet. Create one above, or paste one on the Import page and let AI read it.</div>
                        if len(cards) == 0 and load_error == ""
                        else <div className="stack">
                            <div className="spread">
                                <h2 style={{"margin": "0"}}>{len(cards)} recipe{""
                                        if len(cards) == 1
                                        else "s"}</h2>
                                <input
                                    type="search"
                                    className="search"
                                    placeholder="Search recipes"
                                    aria-label="Search recipes"
                                    value={query}
                                    onInput={lambda (e: any) { query = e.target.value; }}
                                />
                            </div>
                            <div className="grid-cards">
                                {[
                                    <Link
                                        key={c.id}
                                        to={"/recipe/" + c.id}
                                        className="card recipe-card"
                                    >
                                        <strong style={{"fontSize": "1.05rem"}}>{c.name}</strong>
                                        <span
                                            className="muted small"
                                        >Serves {c.servings} · {c.uses} item{""
                                                if c.uses == 1
                                                else "s"}</span>
                                        <span><strong>{money(c.cost_per_serving)}</strong> <span
                                                className="muted small"
                                            >per serving</span></span>
                                        <AllergenChips
                                            allergens={c.allergens}
                                            none_text="no allergens"
                                        />
                                    </Link>
                                    for c in shown
                                ]}
                            </div>
                            {<p className="muted">Nothing matches “{query}”.</p>
                                if len(shown) == 0
                                else None}
                        </div>
                )}
        </div>
    </div>;
}
