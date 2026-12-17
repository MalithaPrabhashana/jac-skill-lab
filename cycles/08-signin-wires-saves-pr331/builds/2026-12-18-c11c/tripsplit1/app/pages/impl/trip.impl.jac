impl expense_by_id(view: TripView, id: str) -> ExpenseView | None {
    for x in view.expenses {
        if x.id == id {
            return x;
        }
    }
    return None;
}

impl shared_text(x: ExpenseView, names: dict[str, str], everyone: int) -> str {
    if x.exact {
        return ", ".join([f"{names.get(s.user, '?')} {money_text(s.cents)}" for s in x.shares]);
    }
    if len(x.shares) == everyone and everyone > 1 {
        return "split equally by everyone";
    }
    return "for " + ", ".join([names.get(s.user, "?") for s in x.shares]);
}

impl page(id: str) -> JsxPage {
    has view: TripView | None = None;
    has failure: str = "";
    has editing: str = "";
    has listError: str = "";
    has leaveError: str = "";

    names = {m.user: m.name for m in view.members} if view is not None else {};
    everyone = len([m for m in view.members if m.current]) if view is not None else 0;

    async def load {
        try {
            view = await trip(id);
        } except RemoteError as err {
            failure = err.detail;
        }
    }

    async can with entry {
        if not await signed_in() {
            navigate("/");
            return;
        }
        await load();
    }

    def saved(v: TripView) {
        view = v;
        editing = "";
    }

    async def drop(x: ExpenseView) {
        listError = "";
        if not window.confirm(f"Delete “{x.what}”?") {
            return;
        }
        try {
            view = await remove_expense(id, x.id);
            if editing == x.id {
                editing = "";
            }
        } except RemoteError as err {
            listError = err.detail;
        }
    }

    async def leave {
        leaveError = "";
        if not window.confirm("Leave this trip?") {
            return;
        }
        try {
            await leave_trip(id);
            navigate("/");
        } except RemoteError as err {
            leaveError = err.detail;
        }
    }

    return <div class="stack">
        <Link to="/" class="backlink">← All trips</Link>
        {(
            <p class="muted">Loading…</p>
                if failure == ""
                else <section class="card stack">
                    <h1>Trip not found</h1>
                    <p class="muted">{failure}</p>
                </section>
        )
            if view is None
            else <div class="stack">
                <section class="card stack">
                    <div class="spread">
                        <h1>{view.name}</h1>
                        <span class="pill">{view.currency}</span>
                    </div>
                    <p class="muted small">Invite code <span class="code">
                            {view.code}
                        </span> — friends enter it on their home page to join.</p>
                </section>
                <div class="trip-grid">
                    <div class="area-bal">
                        <Balances view={view} onChanged={lambda (v: TripView) { view = v; }} />
                    </div>
                    <section class="card stack area-exp">
                        <div class="spread">
                            <h2>Expenses</h2>
                            <button
                                class="primary"
                                disabled={editing == "new"}
                                onClick={lambda { editing = "new"; }}
                            >Add expense</button>
                        </div>
                        {[
                            <ExpenseForm
                                view={view}
                                editing={expense_by_id(view, k)}
                                onSaved={saved}
                                onCancel={lambda { editing = ""; }}
                            />
                            for k in ([editing] if editing != "" else [])
                        ]}
                        <p class="error" role="alert">{listError}</p>
                        {<p class="empty">No expenses yet. Add the first one.</p>
                            if len(view.expenses) == 0
                            else <ul class="list">
                                {[
                                    <li class="expense">
                                        <div class="stack" style="gap:2px;min-width:0">
                                            <span class="what">{x.what}</span>
                                            <span class="muted small">{names.get(
                                                    x.payer, "?"
                                                )} paid · {shared_text(x, names, everyone)}</span>
                                            <span class="muted small">{x.when}</span>
                                            <span class="row">
                                                <button
                                                    class="link"
                                                    onClick={lambda { editing = x.id; }}
                                                >Edit</button>
                                                <button
                                                    class="link danger"
                                                    onClick={lambda { drop(x) }}
                                                >Delete</button>
                                            </span>
                                        </div>
                                        <span class="amt num">{money_text(x.amount)}</span>
                                    </li>
                                    for x in view.expenses
                                ]}
                            </ul>}
                    </section>
                    <section class="card stack area-mem">
                        <h2>Members</h2>
                        <ul class="list">
                            {[
                                <li class="spread">
                                    <span class="stack" style="gap:0;min-width:0">
                                        <span class="tname">
                                            {m.name}
                                            {" (you)" if m.user == view.me else ""}
                                            {"" if m.current else " (left)"}
                                        </span>
                                        <span class="muted small">{m.email}</span>
                                    </span>
                                </li>
                                for m in view.members
                            ]}
                        </ul>
                        <div class="row">
                            <button class="danger" onClick={leave}>Leave trip</button>
                        </div>
                        <p class="error" role="alert">{leaveError}</p>
                    </section>
                </div>
            </div>}
    </div>;
}
