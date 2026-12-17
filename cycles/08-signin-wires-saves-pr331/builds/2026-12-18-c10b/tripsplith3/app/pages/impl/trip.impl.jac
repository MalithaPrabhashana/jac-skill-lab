impl page(id: str) -> JsxPage {
    has view: TripView | None = None;
    has rows: list[ExpenseRow] = [];
    has balances: list[BalanceRow] = [];
    has plan: list[PaymentRow] = [];
    has said: str = "";
    has editing: str = "";
    has what: str = "";
    has amount: str = "";
    has payer: str = "";
    has split: str = "equal";
    has picked: dict[str, bool] = {};
    has exact: dict[str, str] = {};
    has pay_from: str = "";
    has pay_to: str = "";
    has pay_amount: str = "";

    async def load {
        try {
            view = await trip_view(id);
            rows = await expenses_of_trip(id);
            balances = await balances_of_trip(id);
            plan = await settle_up(id);
            if payer == "" {
                acct = await signed_in_account();
                payer = acct.user if acct is not None else "";
            }
        } except RemoteError as err {
            said = err.detail;
        }
    }

    def reset {
        editing = "";
        what = "";
        amount = "";
        split = "equal";
        picked = {};
        exact = {};
    }

    def begin(row: ExpenseRow) {
        editing = row.id;
        what = row.what;
        amount = format_cents(row.cents);
        payer = row.payer;
        split = "exact";
        picked = {s.user: True for s in row.shares};
        exact = {s.user: format_cents(s.cents) for s in row.shares};
        said = "";
    }

    async def save(e: any) {
        e.preventDefault();
        sharers = [u for u in picked.keys() if picked[u]];
        exact_map = {u: exact.get(u, "") for u in sharers} if split == "exact" else {};
        try {
            await save_expense(id, editing, what, amount, payer, sharers, exact_map);
            reset();
            said = "";
            await load();
        } except RemoteError as err {
            said = err.detail;
        }
    }

    async def remove_row(row: ExpenseRow) {
        try {
            await delete_expense(id, row.id);
            if editing == row.id {
                reset();
            }
            said = "";
            await load();
        } except RemoteError as err {
            said = err.detail;
        }
    }

    async def record(e: any) {
        e.preventDefault();
        try {
            await record_payment(id, pay_from, pay_to, pay_amount);
            pay_amount = "";
            said = "";
            await load();
        } except RemoteError as err {
            said = err.detail;
        }
    }

    async def pay_now(row: PaymentRow) {
        try {
            await record_payment(id, row.payer, row.payee, format_cents(row.cents));
            said = "";
            await load();
        } except RemoteError as err {
            said = err.detail;
        }
    }

    async def leave {
        try {
            await leave_trip(id);
            window.location.assign("/");
        } except RemoteError as err {
            said = err.detail;
        }
    }

    async can with entry {
        await load();
    }

    return <section>
        <p><a href="/">All trips</a></p>
        {<p class="error">{said}</p>
            if view is None
            else <div>
                <div class="card">
                    <h1>{view.name}</h1>
                    <p class="muted">Currency {view.currency}</p>
                    <h2>Invite code</h2>
                    <p class="code">{view.code}</p>
                    <p class="muted">Anyone signed in who enters this code joins the trip.</p>
                    <h2>Members</h2>
                    <ul class="list">{[<li key={m.user}>{m.name}</li> for m in view.members]}</ul>
                    <div class="row"><button onClick={leave}>Leave trip</button></div>
                </div>
                <div class="card">
                    <h2>Balances</h2>
                    <ul class="list">
                        {[
                            <li key={b.user}>
                                <div class="between">
                                    <strong>{b.name}</strong>
                                    <span>
                                        {"is owed " + format_cents(b.balance)
                                            if b.balance > 0
                                            else (
                                                "owes " + format_cents(-b.balance)
                                                    if b.balance < 0
                                                    else "settled up"
                                            )}
                                    </span>
                                </div>
                                <div class="muted">Paid {format_cents(
                                        b.paid
                                    )} · share {format_cents(b.owed)} · payments {format_cents(
                                        b.payments
                                    )}</div>
                            </li>
                            for b in balances
                        ]}
                    </ul>
                </div>
                <div class="card">
                    <h2>Settle up</h2>
                    {<p class="muted">Everyone is square.</p>
                        if len(plan) == 0
                        else <ul class="list">
                            {[
                                <li key={p.payer + p.payee}>
                                    <div class="between">
                                        <span>{p.payer_name} pays {p.payee_name}</span>
                                        <strong>{format_cents(p.cents)}</strong>
                                    </div>
                                    <div class="row">
                                        <button
                                            onClick={lambda { pay_now(p) }}
                                        >Record this payment</button>
                                    </div>
                                </li>
                                for p in plan
                            ]}
                        </ul>}
                </div>
                <form class="card" onSubmit={record}>
                    <h2>Record a payment</h2>
                    <p class="muted">From</p>
                    {[
                        <label class="check" key={m.user}>
                            <input
                                type="radio"
                                name="pay-from"
                                checked={pay_from == m.user}
                                onChange={lambda (e: any) { pay_from = m.user; }}
                            />
                            <span>{m.name}</span>
                        </label>
                        for m in view.members
                    ]}
                    <p class="muted">To</p>
                    {[
                        <label class="check" key={m.user}>
                            <input
                                type="radio"
                                name="pay-to"
                                checked={pay_to == m.user}
                                onChange={lambda (e: any) { pay_to = m.user; }}
                            />
                            <span>{m.name}</span>
                        </label>
                        for m in view.members
                    ]}
                    <label for="pay-amount">Amount ({view.currency})</label>
                    <input
                        id="pay-amount"
                        inputmode="decimal"
                        value={pay_amount}
                        onInput={lambda (e: any) { pay_amount = e.target.value; }}
                    />
                    <div class="row">
                        <button class="primary" type="submit">Record payment</button>
                    </div>
                </form>
                <form class="card" onSubmit={save}>
                    <h2>{"Change expense" if editing != "" else "Add an expense"}</h2>
                    <label for="what">What it was for</label>
                    <input
                        id="what"
                        value={what}
                        onInput={lambda (e: any) { what = e.target.value; }}
                    />
                    <label for="amount">Amount ({view.currency})</label>
                    <input
                        id="amount"
                        inputmode="decimal"
                        value={amount}
                        onInput={lambda (e: any) { amount = e.target.value; }}
                    />
                    <p class="muted">Paid by</p>
                    {[
                        <label class="check" key={m.user}>
                            <input
                                type="radio"
                                name="payer"
                                checked={payer == m.user}
                                onChange={lambda (e: any) { payer = m.user; }}
                            />
                            <span>{m.name}</span>
                        </label>
                        for m in view.members
                    ]}
                    <p class="muted">Shared by</p>
                    <div class="row">
                        <button
                            type="button"
                            onClick={lambda { split = "equal"; }}
                        >Split equally</button>
                        <button
                            type="button"
                            onClick={lambda { split = "exact"; }}
                        >Exact amounts</button>
                    </div>
                    {[
                        <div class="check" key={m.user}>
                            <label><input
                                    type="checkbox"
                                    checked={picked.get(m.user, False)}
                                    onChange={lambda (e: any) { picked = {**picked, m.user: e.target.checked}; }}
                                /> {m.name}</label>
                            {<input
                                class="amt"
                                inputmode="decimal"
                                placeholder="0.00"
                                value={exact.get(m.user, "")}
                                onInput={lambda (e: any) { exact = {**exact, m.user: e.target.value}; }}
                            />
                                if split == "exact" and picked.get(m.user, False)
                                else <span></span>}
                        </div>
                        for m in view.members
                    ]}
                    <p class="error">{said}</p>
                    <div class="row">
                        <button class="primary" type="submit">
                            {"Save" if editing != "" else "Add expense"}
                        </button>
                        {<button type="button" onClick={lambda { reset(); }}>Cancel</button>
                            if editing != ""
                            else <span></span>}
                    </div>
                </form>
                <div class="card">
                    <h2>Expenses and payments</h2>
                    {<p class="muted">Nothing recorded yet.</p>
                        if len(rows) == 0
                        else <ul class="list">
                            {[
                                <li key={r.id}>
                                    <div class="between">
                                        <strong>
                                            {("Payment to " + r.shares[0].name)
                                                if r.kind == "payment"
                                                else r.what}
                                        </strong>
                                        <span>{format_cents(r.cents)}</span>
                                    </div>
                                    <div class="muted">
                                        {"Paid by "
                                            + r.payer_name
                                            + (
                                                ", shared by "
                                                    + ", ".join([s.name for s in r.shares])
                                                    if r.kind == "expense"
                                                    else ""
                                            )}
                                    </div>
                                    <div class="row">
                                        {<button onClick={lambda { begin(r); }}>Edit</button>
                                            if r.kind == "expense"
                                            else <span></span>}
                                        <button onClick={lambda { remove_row(r) }}>Delete</button>
                                    </div>
                                </li>
                                for r in rows
                            ]}
                        </ul>}
                </div>
            </div>}
    </section>;
}
