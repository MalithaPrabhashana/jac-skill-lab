impl page -> JsxPage {
    has items: list[IngredientView] = [];
    has loading: bool = True;
    has error: str = "";
    has editing: str = "";
    has name: str = "";
    has unit: str = "g";
    has price: str = "";
    has picked: list[str] = [];
    has problem: str = "";
    has busy: bool = False;
    has filter_text: str = "";

    shown = [v for v in items if filter_text.strip().lower() in v.name.lower()];

    async def load {
        loading = True;
        error = "";
        try {
            items = await list_ingredients();
        } except RemoteError as err {
            error = "Couldn't load your larder: " + err.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    def reset {
        editing = "";
        name = "";
        unit = "g";
        price = "";
        picked = [];
        problem = "";
    }

    def start_edit(v: IngredientView) {
        editing = v.id;
        name = v.name;
        unit = v.unit;
        price = str(v.price);
        picked = v.allergens;
        problem = "";
        window.scrollTo(0, 0);
    }

    def toggle(a: str, on: bool) {
        picked = [x for x in ALLERGENS if (x in picked and x != a) or (x == a and on)];
    }

    async def save(e: any) {
        e.preventDefault();
        problem = "";
        value = parseFloat(price);
        if name.strip() == "" {
            problem = "Give the ingredient a name.";
            return;
        }
        if isNaN(value) or value < 0 {
            problem = "Enter a price per unit, such as 0.02.";
            return;
        }
        busy = True;
        try {
            if editing == "" {
                await add_ingredient(name, unit, value, picked);
            } else {
                await update_ingredient(editing, name, unit, value, picked);
            }
            reset();
            items = await list_ingredients();
        } except RemoteError as err {
            problem = err.detail;
        }
        busy = False;
    }

    async def drop(v: IngredientView) {
        if not window.confirm(f"Remove {v.name} from your larder?") {
            return;
        }
        error = "";
        try {
            await delete_ingredient(v.id);
            items = await list_ingredients();
        } except RemoteError as err {
            error = err.detail;
        }
    }

    return <div class="page">
        <div class="page-head">
            <h1>Your larder</h1>
            <p
                class="muted"
            >Ingredients you cook with, their price per unit and the allergens they carry.</p>
        </div>
        <div class="grid-2">
            <form class="card stack" onSubmit={save}>
                <h2>{"Edit ingredient" if editing != "" else "Add an ingredient"}</h2>
                <label class="field">
                    <span>Name</span>
                    <input
                        name="ingredient-name"
                        value={name}
                        placeholder="Plain flour"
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
                        <span>{"Price per " + unit}</span>
                        <input
                            name="price"
                            inputmode="decimal"
                            value={price}
                            placeholder="0.00"
                            onInput={lambda (e: any) { price = e.target.value; }}
                        />
                    </label>
                </div>
                <fieldset class="field">
                    <legend>Allergens it contains</legend>
                    <div class="chips-pick">
                        {[
                            <label class="pick">
                                <input
                                    type="checkbox"
                                    name={"allergen-" + a}
                                    checked={a in picked}
                                    onChange={lambda (e: any) { toggle(a, e.target.checked); }}
                                />
                                <span>{a}</span>
                            </label>
                            for a in ALLERGENS
                        ]}
                    </div>
                </fieldset>
                {<ErrorNote message={problem} /> if problem != "" else None}
                <div class="row">
                    <button class="btn primary" type="submit" disabled={busy}>
                        {"Saving…"
                            if busy
                            else ("Save changes" if editing != "" else "Add to larder")}
                    </button>
                    {<button class="btn ghost" type="button" onClick={reset}>Cancel</button>
                        if editing != ""
                        else None}
                </div>
            </form>
            <section class="card">
                <div class="row between">
                    <h2>Ingredients <span class="count">{len(items)}</span></h2>
                    <input
                        class="search"
                        placeholder="Filter"
                        value={filter_text}
                        onInput={lambda (e: any) { filter_text = e.target.value; }}
                    />
                </div>
                {<ErrorNote message={error} onRetry={load} /> if error != "" else None}
                {<Spinner label="Loading your larder" /> if loading else None}
                {<p class="empty">Your larder is empty. Add your first ingredient.</p>
                    if not loading and len(items) == 0 and error == ""
                    else None}
                <ul class="list">
                    {[
                        <li class="list-row">
                            <div class="grow">
                                <div class="title">{v.name}</div>
                                <div class="muted small">{unit_money(v.price)} per {v.unit}</div>
                            </div>
                            <div class="chips">
                                {[<span class={"chip a-" + a}>{a}</span> for a in v.allergens]}
                            </div>
                            <div class="row-actions">
                                <button
                                    class="btn small ghost"
                                    onClick={lambda { start_edit(v); }}
                                >Edit</button>
                                <button
                                    class="btn small ghost danger"
                                    onClick={lambda { drop(v) }}
                                >Delete</button>
                            </div>
                        </li>
                        for v in shown
                    ]}
                </ul>
            </section>
        </div>
    </div>;
}
