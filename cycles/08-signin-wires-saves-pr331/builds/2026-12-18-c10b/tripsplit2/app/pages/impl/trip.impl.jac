impl cents_or(text: str) -> int {
    try {
        return parse_cents(text);
    } except ValueError {
        return -1;
    }
}

impl toggled(items: list[str], item: str, on: bool) -> list[str] {
    rest = [x for x in items if x != item];
    return rest + [item] if on else rest;
}

impl ExpenseForm(
    view: TripView,
    editing: ExpenseView | None,
    on_saved: Callable[[TripView], None],
    on_cancel: Callable[[], None],
) -> JsxElement {
    has what: str = editing.what if editing is not None else "";
    has amount: str = editing.amount if editing is not None else "";
    has payer: str = editing.payer if editing is not None else view.me;
    has sharers: list[str] = [s.user for s in editing.shares]
        if editing is not None
        else [m.user for m in view.members];
    has exact: bool = editing.exact if editing is not None else False;
    has amounts: dict[str, str] = {s.user: s.amount for s in editing.shares}
        if editing is not None
        else {};
    has problem: str = "";
    has busy: bool = False;

    total = cents_or(amount);
    chosen = [m.user for m in view.members if m.user in sharers];
    parts = split_equal(total, len(chosen)) if total > 0 and len(chosen) > 0 else [];
    equal_text = {u: fmt_cents(parts[i]) for (i, u) in enumerate(chosen)} if len(parts) > 0 else {};
    given = [cents_or(amounts.get(u, "") or "0") for u in chosen];
    assigned = sum([g for g in given if g > 0]);
    left_over = total - assigned if total > 0 else 0;

    async def save(e: any) {
        e.preventDefault();
        problem = "";
        busy = True;
        draft = ExpenseDraft(
            what=what,
            amount=amount,
            payer=payer,
            sharers=[m.user for m in view.members if m.user in sharers],
            exact=exact,
            amounts={u: amounts.get(u, "") for u in sharers} if exact else {},
        );
        try {
            if editing is not None {
                changed: TripView = await change_expense(editing.id, draft);
                on_saved(changed);
            } else {
                added: TripView = await new_expense(view.id, draft);
                on_saved(added);
            }
        } except RemoteError as err {
            problem = err.detail;
        }
        busy = False;
    }

    return <form class="card stack" onSubmit={save}>
        <h2>{"Edit expense" if editing is not None else "Add an expense"}</h2>
        <div class="row">
            <label class="field grow">
                <span>What was it for?</span>
                <input
                    value={what}
                    maxlength="80"
                    placeholder="Dinner at Ramiro"
                    onInput={lambda (e: any) { what = e.target.value; }}
                />
            </label>
            <label class="field">
                <span>Amount ({view.currency})</span>
                <input
                    value={amount}
                    inputmode="decimal"
                    placeholder="0.00"
                    onInput={lambda (e: any) { amount = e.target.value; }}
                />
            </label>
        </div>
        <label class="field">
            <span>Paid by</span>
            <select value={payer} onChange={lambda (e: any) { payer = e.target.value; }}>
                {[
                    <option value={m.user}>
                        {m.name + (" (you)" if m.user == view.me else "")}
                    </option>
                    for m in view.members
                ]}
            </select>
        </label>
        <div class="spread">
            <span class="field">Shared by</span>
            <div class="seg" role="group" aria-label="How it is shared">
                <button
                    type="button"
                    class={"on" if not exact else ""}
                    aria-pressed={"false" if exact else "true"}
                    onClick={lambda { exact = False; }}
                >Equally</button>
                <button
                    type="button"
                    class={"on" if exact else ""}
                    aria-pressed={"true" if exact else "false"}
                    onClick={lambda { exact = True; }}
                >Exact amounts</button>
            </div>
        </div>
        <div class="stack">
            {[
                <div class="share-row">
                    <input
                        type="checkbox"
                        aria-label={f"{m.name} shares this"}
                        checked={m.user in sharers}
                        onChange={lambda (e: any) { sharers = toggled(sharers, m.user, e.target.checked); }}
                    />
                    <span class="who-label">{m.name}</span>
                    {<input
                        value={amounts.get(m.user, "")}
                        inputmode="decimal"
                        placeholder="0.00"
                        aria-label={f"{m.name}'s share"}
                        disabled={m.user not in sharers}
                        onInput={lambda (e: any) { amounts = {**amounts, m.user: e.target.value}; }}
                    />
                        if exact
                        else <span class="amount muted">{equal_text.get(m.user, "—")}</span>}
                </div>
                for m in view.members
            ]}
        </div>
        <p class={"small-text " + ("owe" if left_over != 0 else "owed")}>
            {(
                ("Left to assign: " + fmt_cents(left_over))
                    if left_over != 0
                    else "The shares add up to the amount."
            )
                if exact and total > 0
                else ""}
        </p>
        <p class="error" role="alert">{problem}</p>
        <div class="row">
            <button type="submit" disabled={busy}>
                {"Save changes" if editing is not None else "Add expense"}
            </button>
            <button type="button" class="ghost" onClick={lambda { on_cancel(); }}>Cancel</button>
        </div>
    </form>;
}

impl ExpenseCard(
    e: ExpenseView,
    on_edit: Callable[[str], None],
    on_delete: Callable[[str], Coroutine[any, any, None]],
) -> JsxElement {
    return <li class="card expense">
        <div class="expense-head">
            <span class="expense-what">{e.what}</span>
            <span class="amount">{e.amount}</span>
        </div>
        <span class="muted small-text">Paid by {e.payer_name} · {"exact shares"
                if e.exact
                else "split equally"}</span>
        <span class="small-text">{" · ".join([s.name + " " + s.amount for s in e.shares])}</span>
        <div class="row">
            <button class="ghost small" onClick={lambda { on_edit(e.id); }}>Edit</button>
            <button class="danger small" onClick={lambda { on_delete(e.id) }}>Delete</button>
        </div>
    </li>;
}

impl page(id: str) -> JsxPage {
    has view: TripView = TripView(id="", name="", currency="", code="", me="", members=[]);
    has loaded: bool = False;
    has problem: str = "";
    has notice: str = "";
    has busy: bool = False;
    has adding: bool = False;
    has editing_id: str = "";
    has pay_from: str = "";
    has pay_to: str = "";
    has pay_amount: str = "";
    has pay_problem: str = "";
    has leave_problem: str = "";

    add_forms = [view] if loaded and adding else [];
    edit_forms = [x for x in view.expenses if x.id == editing_id];

    async def load {
        try {
            view = await get_trip(id);
            others = [m.user for m in view.members if m.user != view.me];
            pay_from = view.me;
            pay_to = others[0] if len(others) > 0 else "";
            loaded = True;
            problem = "";
        } except RemoteError as err {
            loaded = False;
            problem = err.detail;
        }
    }

    async can with entry {
        if not await signed_in() {
            navigate("/signin");
        } else {
            await load();
        }
    }

    def saved(v: TripView) {
        view = v;
        adding = False;
        editing_id = "";
    }

    def closed {
        adding = False;
        editing_id = "";
    }

    async def remove(expense_id: str) {
        if not window.confirm("Delete this expense?") {
            return;
        }
        notice = "";
        try {
            view = await drop_expense(expense_id);
        } except RemoteError as err {
            notice = err.detail;
        }
    }

    async def pay(e: any) {
        e.preventDefault();
        pay_problem = "";
        busy = True;
        try {
            view = await new_payment(id, pay_from, pay_to, pay_amount);
            pay_amount = "";
        } except RemoteError as err {
            pay_problem = err.detail;
        }
        busy = False;
    }

    async def settle_one(t: Transfer) {
        if not window.confirm(f"Record that {t.from_name} paid {t.to_name} {t.amount}?") {
            return;
        }
        notice = "";
        busy = True;
        try {
            view = await new_payment(id, t.from_user, t.to_user, t.amount);
        } except RemoteError as err {
            notice = err.detail;
        }
        busy = False;
    }

    async def unpay(payment_id: str) {
        if not window.confirm("Delete this payment?") {
            return;
        }
        notice = "";
        try {
            view = await drop_payment(payment_id);
        } except RemoteError as err {
            notice = err.detail;
        }
    }

    async def go {
        busy = True;
        leave_problem = "";
        try {
            await leave(id);
            navigate("/");
        } except RemoteError as err {
            leave_problem = err.detail;
        }
        busy = False;
    }

    return <div class="stack">
        <p><Link to="/">← All trips</Link></p>
        <p class="error" role="alert">{problem}</p>
        {<div class="stack">
            <div class="spread">
                <div>
                    <h1>{view.name}</h1>
                    <p class="muted">{view.currency} · {len(view.members)} {"member"
                            if len(view.members) == 1
                            else "members"}</p>
                </div>
                <div class="card small-text">
                    Invite code <span class="code">{view.code}</span></div>
            </div>
            <p class="error" role="alert">{notice}</p>
            <div class="trip-grid">
                <div class="side stack">
                    <section class="card">
                        <h2>Balances</h2>
                        <table class="table">
                            <thead>
                                <tr>
                                    <th scope="col">Member</th>
                                    <th scope="col">Paid</th>
                                    <th scope="col">Owes</th>
                                    <th scope="col">Balance</th>
                                </tr>
                            </thead>
                            <tbody>
                                {[
                                    <tr>
                                        <td>{b.name}{" (you)" if b.user == view.me else ""}</td>
                                        <td class="amount">{b.paid}</td>
                                        <td class="amount">{b.owes}</td>
                                        <td
                                            class={"amount " + ("owe" if b.balance_cents < 0 else ("owed" if b.balance_cents > 0 else ""))}
                                        >{b.balance}</td>
                                    </tr>
                                    for b in view.balances
                                ]}
                            </tbody>
                        </table>
                        <p
                            class="muted small-text"
                        >A payment counts as paid by the member who sent it and owed by the one who got it.</p>
                    </section>
                    <section class="card stack">
                        <h2>Settle up</h2>
                        {<p class="empty">Everyone is settled up.</p>
                            if len(view.settle) == 0
                            else None}
                        <ul class="list settle">
                            {[
                                <li>
                                    <span><strong>{t.from_name}</strong> pays <strong>
                                            {t.to_name}
                                        </strong> <span class="amount">{t.amount}</span></span>
                                    <button
                                        class="ghost small"
                                        disabled={busy}
                                        onClick={lambda { settle_one(t) }}
                                    >Record</button>
                                </li>
                                for t in view.settle
                            ]}
                        </ul>
                    </section>
                    <form class="card stack" onSubmit={pay}>
                        <h2>Record a payment</h2>
                        <div class="row">
                            <label class="field grow">
                                <span>From</span>
                                <select
                                    value={pay_from}
                                    onChange={lambda (e: any) { pay_from = e.target.value; }}
                                >
                                    {[
                                        <option value={m.user}>{m.name}</option>
                                        for m in view.members
                                    ]}
                                </select>
                            </label>
                            <label class="field grow">
                                <span>To</span>
                                <select
                                    value={pay_to}
                                    onChange={lambda (e: any) { pay_to = e.target.value; }}
                                >
                                    {[
                                        <option value={m.user}>{m.name}</option>
                                        for m in view.members
                                    ]}
                                </select>
                            </label>
                        </div>
                        <label class="field">
                            <span>Amount ({view.currency})</span>
                            <input
                                value={pay_amount}
                                inputmode="decimal"
                                placeholder="0.00"
                                onInput={lambda (e: any) { pay_amount = e.target.value; }}
                            />
                        </label>
                        <p class="error" role="alert">{pay_problem}</p>
                        <button type="submit" disabled={busy}>Record payment</button>
                    </form>
                </div>
                <div class="main stack">
                    <section class="stack">
                        <div class="spread">
                            <h2>Expenses</h2>
                            <button
                                disabled={adding or editing_id != ""}
                                onClick={lambda {
                                    adding = True;
                                    editing_id = "";
                                }}
                            >Add expense</button>
                        </div>
                        {[
                            <ExpenseForm
                                view={v}
                                editing={None}
                                on_saved={saved}
                                on_cancel={closed}
                            />
                            for v in add_forms
                        ]}
                        {[
                            <ExpenseForm
                                view={view}
                                editing={x}
                                on_saved={saved}
                                on_cancel={closed}
                            />
                            for x in edit_forms
                        ]}
                        {<p class="empty">No expenses yet.</p> if len(view.expenses) == 0 else None}
                        <ul class="list">
                            {[
                                <ExpenseCard
                                    e={x}
                                    on_edit={lambda (eid: str) {
                                        adding = False;
                                        editing_id = eid;
                                    }}
                                    on_delete={remove}
                                />
                                for x in view.expenses
                            ]}
                        </ul>
                    </section>
                    <section class="stack">
                        <h2>Payments</h2>
                        {<p class="empty">No payments yet.</p> if len(view.payments) == 0 else None}
                        <ul class="list">
                            {[
                                <li class="card spread">
                                    <span>{p.from_name} paid {p.to_name} <span class="amount">
                                            {p.amount}
                                        </span></span>
                                    <button
                                        class="danger small"
                                        onClick={lambda { unpay(p.id) }}
                                    >Delete</button>
                                </li>
                                for p in view.payments
                            ]}
                        </ul>
                    </section>
                    <section class="card">
                        <h2>Members</h2>
                        <ul class="list">
                            {[
                                <li class="spread">
                                    <span>{m.name} <span class="muted small-text">
                                            {m.email}
                                        </span></span>
                                    {<span class="tag">you</span> if m.user == view.me else None}
                                </li>
                                for m in view.members
                            ]}
                        </ul>
                    </section>
                    <section class="card stack">
                        <h2>Leave this trip</h2>
                        <p
                            class="muted small-text"
                        >You can leave once your balance in this trip is zero.</p>
                        <p class="error" role="alert">{leave_problem}</p>
                        <div>
                            <button class="danger" disabled={busy} onClick={go}>Leave trip</button>
                        </div>
                    </section>
                </div>
            </div>
        </div>
            if loaded
            else None}
    </div>;
}
