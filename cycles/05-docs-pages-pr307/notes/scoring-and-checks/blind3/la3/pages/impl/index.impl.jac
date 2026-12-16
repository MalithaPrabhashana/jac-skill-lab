impl page -> JsxPage {
    has recipes: list[RecipeSummary] = [];
    has loading: bool = True;
    has load_error: str = "";
    has name: str = "";
    has servings: str = "4";
    has steps: str = "";
    has problem: str = "";
    has saving: bool = False;

    async def load {
        loading = True;
        load_error = "";
        try {
            recipes = await list_recipes();
        } except RemoteError as err {
            load_error = "Couldn't load your recipes: " + err.detail;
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
        if isNaN(count) {
            problem = "Enter how many servings it makes.";
            return;
        }
        saving = True;
        try {
            done: Saved = await save_recipe("", name, count, steps.split("\n"));
            if done.ok {
                navigate("/recipe/" + done.id);
            } else {
                problem = done.error;
            }
        } except RemoteError as err {
            problem = "Couldn't save: " + err.detail;
        }
        saving = False;
    }

    return <div>
        <div className="page-head">
            <div>
                <h1>Recipes</h1>
                <p
                >Open a recipe to say what it uses. A recipe can use other recipes, like a sauce or a dough.</p>
            </div>
            <Link to="/import"><button type="button">Paste a recipe with AI</button></Link>
        </div>
        <div className="two-col">
            <section aria-labelledby="recipe-list">
                <h2 id="recipe-list" className="sr-only">Your recipes</h2>
                {<Loading /> if loading else None}
                {<ErrorNote text={load_error} on_retry={load} /> if load_error != "" else None}
                {<div
                    className="card empty"
                >No recipes yet. Start one with the form, or paste one in.</div>
                    if not loading and load_error == "" and len(recipes) == 0
                    else None}
                <div className="grid">
                    {[
                        <Link key={r.id} to={"/recipe/" + r.id} className="card recipe-card">
                            <h3>{r.name}</h3>
                            <div className="muted small-text">{r.servings} serving{""
                                    if r.servings == 1
                                    else "s"} · uses {r.uses} item{"" if r.uses == 1 else "s"}</div>
                            <div style={{"margin": "0.4rem 0"}}><span className="stat">
                                    {money(r.cost_per_serving)}
                                </span> <span className="muted small-text">per serving</span></div>
                            <AllergenTags allergens={r.allergens} />
                        </Link>
                        for r in recipes
                    ]}
                </div>
            </section>
            <section className="card" aria-labelledby="new-recipe">
                <h2 id="new-recipe">New recipe</h2>
                <form onSubmit={create}>
                    <div className="field">
                        <label htmlFor="r-name">Name</label>
                        <input
                            id="r-name"
                            value={name}
                            placeholder="Tomato sauce"
                            onInput={lambda (e: any) { name = e.target.value; }}
                        />
                    </div>
                    <div className="field">
                        <label htmlFor="r-serv">Servings it makes</label>
                        <input
                            id="r-serv"
                            type="number"
                            min="1"
                            value={servings}
                            onInput={lambda (e: any) { servings = e.target.value; }}
                        />
                    </div>
                    <div className="field">
                        <label htmlFor="r-steps">Steps <span
                                className="muted"
                            >(one per line)</span></label>
                        <textarea
                            id="r-steps"
                            value={steps}
                            rows={5}
                            onInput={lambda (e: any) { steps = e.target.value; }}
                        ></textarea>
                    </div>
                    {<div className="notice error" role="alert">{problem}</div>
                        if problem != ""
                        else None}
                    <button type="submit" className="primary" disabled={saving}>
                        {"Creating…" if saving else "Create recipe"}
                    </button>
                </form>
            </section>
        </div>
    </div>;
}
