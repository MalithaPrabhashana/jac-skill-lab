impl page -> JsxPage {
    has items: list[IngredientView] = [];
    has loading: bool = True;
    has problem: str = "";
    has editing: str = "";
    has name: str = "";
    has unit: str = "g";
    has price: str = "";
    has picked: list[str] = [];
    has form_problem: str = "";
    has saving: bool = False;
    has told: str = "";
    has search: str = "";

    async def load {
        loading = True;
        problem = "";
        try {
            items = await list_ingredients();
        } except RemoteError as err {
            problem = "Couldn't load your larder: " + err.detail;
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
        form_problem = "";
    }

    def edit(it: IngredientView) {
        editing = it.id;
        name = it.name;
        unit = it.unit;
        price = str(it.price);
        picked = it.allergens;
        form_problem = "";
        told = "";
        window.scrollTo(0, 0);
    }

    def toggle(a: str) {
        if a in picked {
            picked = [x for x in picked if x != a];
        } else {
            picked = picked + [a];
        }
    }

    async def submit(e: any) {
        e.preventDefault();
        form_problem = "";
        told = "";
        amount = 0.0;
        try {
            amount = float(price.strip());
        } except Exception {
            form_problem = "Enter the price as a number, such as 0.02.";
            return;
        }
        if price.strip() == "" or amount != amount {
            form_problem = "Enter the price as a number, such as 0.02.";
            return;
        }
        saving = True;
        try {
            saved: IngredientView = await save_ingredient(editing, name, unit, amount, picked);
            told = ("Updated " if editing != "" else "Added ") + saved.name + ".";
            reset_form();
            await load();
        } except RemoteError as err {
            form_problem = err.detail;
        }
        saving = False;
    }

    async def remove(it: IngredientView) {
        if not window.confirm("Remove " + it.name + " from your larder?") {
            return;
        }
        told = "";
        problem = "";
        try {
            await delete_ingredient(it.id);
            if editing == it.id {
                reset_form();
            }
            told = "Removed " + it.name + ".";
            await load();
        } except RemoteError as err {
            problem = err.detail;
        }
    }

    needle = search.strip().lower();
    shown = [it for it in items if needle == "" or needle in it.name.lower()];

    return <div className="page">
        <div className="page-head">
            <div>
                <h1>Larder</h1>
                <p
                    className="muted"
                >Ingredients, what they cost per unit, and the allergens they carry.</p>
            </div>
        </div>
        <div className="two-col">
            <form className="card stack" onSubmit={submit}>
                <h2>{"Edit ingredient" if editing != "" else "Add an ingredient"}</h2>
                <label className="field">Name
                    <input
                        value={name}
                        placeholder="Plain flour"
                        onInput={lambda (e: any) { name = e.target.value; }}
                    /></label>
                <div className="row">
                    <label className="field">Unit
                        <select value={unit} onChange={lambda (e: any) { unit = e.target.value; }}>
                            {[<option key={u} value={u}>{u}</option> for u in UNITS]}
                        </select></label>
                    <label className="field">Price per {unit}<input
                            inputMode="decimal"
                            value={price}
                            placeholder="0.002"
                            onInput={lambda (e: any) { price = e.target.value; }}
                        /></label>
                </div>
                <fieldset className="field">
                    <legend>Allergens</legend>
                    <div className="chips">
                        {[
                            <label
                                key={a}
                                className={"chip toggle on" if a in picked else "chip toggle"}
                            >
                                <input
                                    type="checkbox"
                                    checked={a in picked}
                                    onChange={lambda { toggle(a) }}
                                />
                                {a}
                            </label>
                            for a in ALLERGENS
                        ]}
                    </div>
                </fieldset>
                <ErrorBox message={form_problem} />
                <div className="row">
                    <button className="btn primary" type="submit" disabled={saving}>
                        {"Saving…"
                            if saving
                            else ("Save changes" if editing != "" else "Add ingredient")}
                    </button>
                    {<button
                        className="btn ghost"
                        type="button"
                        onClick={reset_form}
                    >Cancel</button>
                        if editing != ""
                        else None}
                </div>
            </form>
            <section className="card">
                <div className="row spread">
                    <h2>Your ingredients <span className="count">{len(items)}</span></h2>
                    <input
                        className="search"
                        placeholder="Search"
                        value={search}
                        onInput={lambda (e: any) { search = e.target.value; }}
                    />
                </div>
                <Notice message={told} />
                <ErrorBox message={problem} onRetry={load} />
                {<Spinner /> if loading and len(items) == 0 else None}
                {<p className="empty">Your larder is empty. Add your first ingredient.</p>
                    if not loading and len(items) == 0 and problem == ""
                    else None}
                <ul className="list">
                    {[
                        <li key={it.id} className="list-row">
                            <div className="grow">
                                <div className="title">{it.name}</div>
                                <div className="muted small">{unit_price(
                                        it.price
                                    )} per {it.unit}</div>
                            </div>
                            <div className="chips">
                                {[
                                    <span key={a} className={"chip allergen " + a}>{a}</span>
                                    for a in it.allergens
                                ]}
                            </div>
                            <button
                                className="btn ghost small"
                                onClick={lambda { edit(it) }}
                            >Edit</button>
                            <button
                                className="btn danger small"
                                onClick={lambda { remove(it) }}
                            >Remove</button>
                        </li>
                        for it in shown
                    ]}
                </ul>
            </section>
        </div>
    </div>;
}
