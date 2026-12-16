impl page -> JsxPage {
    has items: list[IngredientInfo] = [];
    has loading: bool = True;
    has load_error: str = "";
    has editing: str = "";
    has name: str = "";
    has unit: str = "g";
    has price: str = "";
    has picked: list[str] = [];
    has form_error: str = "";
    has said: str = "";
    has saving: bool = False;
    has allergen_names: list[str] = list(ALLERGENS);

    async def load {
        loading = True;
        load_error = "";
        try {
            items = await list_ingredients();
        } except RemoteError as err {
            load_error = err.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    def reset_form {
        editing = "";
        name = "";
        unit = "g";
        price = "";
        picked = [];
        form_error = "";
    }

    def start_edit(it: IngredientInfo) {
        editing = it.id;
        name = it.name;
        unit = it.unit;
        price = unit_price(it.price).replace("$", "");
        picked = list(it.allergens);
        form_error = "";
        said = "";
        window.scrollTo(0, 0);
    }

    def toggle(a: str) {
        picked = [x for x in picked if x != a] if a in picked else picked + [a];
    }

    async def save(e: any) {
        e.preventDefault();
        cost = parse_number(price);
        if name.strip() == "" {
            form_error = "Give the ingredient a name.";
            return;
        }
        if cost < 0.0 {
            form_error = "Enter the price per unit as a number, such as 0.004.";
            return;
        }
        saving = True;
        form_error = "";
        try {
            result: Saved = await (
                update_ingredient(editing, name, unit, cost, picked)
                    if editing != ""
                    else add_ingredient(name, unit, cost, picked)
            );
            if result.ok {
                said = result.message;
                reset_form();
                await load();
            } else {
                form_error = result.message;
            }
        } except RemoteError as err {
            form_error = err.detail;
        }
        saving = False;
    }

    async def drop(it: IngredientInfo) {
        warning = f"Remove {it.name} from your larder?";
        if it.used_by > 0 {
            warning = f"{it.name} is used by {it.used_by} recipe(s). Removing it takes it out of "
                f"them too. Remove it?";
        }
        if not window.confirm(warning) {
            return;
        }
        try {
            result: Saved = await delete_ingredient(it.id);
            said = result.message;
            if editing == it.id {
                reset_form();
            }
            await load();
        } except RemoteError as err {
            said = err.detail;
        }
    }

    return <section class="page">
        <header class="page-head">
            <div>
                <h1>Your larder</h1>
                <p
                    class="muted"
                >Ingredients you cook with, what a unit of each costs, and the allergens it carries.</p>
            </div>
        </header>
        {<Notice message={said} tone="good" /> if said != "" else None}
        <div class="split">
            <form class="card stack" onSubmit={save} aria-label="Ingredient">
                <h2>{"Change ingredient" if editing != "" else "Add an ingredient"}</h2>
                <label class="field">
                    <span>Name</span>
                    <input
                        name="name"
                        placeholder="Plain flour"
                        value={name}
                        onInput={lambda (e: any) { name = e.target.value; }}
                    />
                </label>
                <div class="row">
                    <label class="field">
                        <span>Unit</span>
                        <select
                            name="unit"
                            value={unit}
                            onChange={lambda (e: any) { unit = e.target.value; }}
                        >{[<option value={u}>{u}</option> for u in UNITS]}</select>
                    </label>
                    <label class="field grow">
                        <span>Price per {unit}</span>
                        <input
                            name="price"
                            inputmode="decimal"
                            placeholder="0.004"
                            value={price}
                            onInput={lambda (e: any) { price = e.target.value; }}
                        />
                    </label>
                </div>
                <fieldset class="field">
                    <legend>Allergens it contains</legend>
                    <div class="checks">
                        {[
                            <label class={"check" + (" on" if a in picked else "")}>
                                <input
                                    type="checkbox"
                                    checked={a in picked}
                                    onChange={lambda { toggle(a); }}
                                />
                                {a}
                            </label>
                            for a in allergen_names
                        ]}
                    </div>
                </fieldset>
                {<Notice message={form_error} tone="bad" /> if form_error != "" else None}
                <div class="actions">
                    <button type="submit" class="btn primary" disabled={saving}>
                        {"Saving…"
                            if saving
                            else ("Save changes" if editing != "" else "Add to larder")}
                    </button>
                    {<button type="button" class="btn ghost" onClick={reset_form}>Cancel</button>
                        if editing != ""
                        else None}
                </div>
            </form>
            <div class="card">
                {<Spinner label="Loading your larder…" />
                    if loading
                    else (
                        <ErrorNote message={load_error} retry={load} />
                            if load_error != ""
                            else (
                                <Empty
                                    title="Your larder is empty."
                                    hint="Add the ingredients you cook with, starting with the form."
                                />
                                    if len(items) == 0
                                    else <div class="table-wrap">
                                        <table class="table">
                                            <thead>
                                                <tr>
                                                    <th>Ingredient</th>
                                                    <th>Price</th>
                                                    <th>Allergens</th>
                                                    <th><span class="sr-only">Actions</span></th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                {[
                                                    <tr>
                                                        <td>
                                                            <strong>{it.name}</strong>
                                                            <span class="muted small block">
                                                                {(
                                                                    "used in "
                                                                    + str(it.used_by)
                                                                    + " recipe"
                                                                    + (
                                                                        ""
                                                                            if it.used_by == 1
                                                                            else "s"
                                                                    )
                                                                )
                                                                    if it.used_by > 0
                                                                    else "not used yet"}
                                                            </span>
                                                        </td>
                                                        <td class="num">{unit_price(
                                                                it.price
                                                            )} / {it.unit}</td>
                                                        <td>
                                                            <Chips
                                                                names={it.allergens}
                                                                none_text="none"
                                                            />
                                                        </td>
                                                        <td class="row-actions">
                                                            <button
                                                                type="button"
                                                                class="btn small"
                                                                onClick={lambda { start_edit(it); }}
                                                            >Edit</button>
                                                            <button
                                                                type="button"
                                                                class="btn small danger"
                                                                onClick={lambda { drop(it) }}
                                                            >Remove</button>
                                                        </td>
                                                    </tr>
                                                    for it in items
                                                ]}
                                            </tbody>
                                        </table>
                                    </div>
                            )
                    )}
            </div>
        </div>
    </section>;
}
