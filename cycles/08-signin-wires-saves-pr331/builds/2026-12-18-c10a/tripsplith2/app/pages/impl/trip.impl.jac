impl page(id: str) -> JsxPage {
    has view: TripView = TripView();
    has loaded: bool = False;
    has error: str = "";
    has notice: str = "";
    has editing: str = "";
    has what: str = "";
    has amount: str = "";
    has payer: str = "";
    has mode: str = "equal";
    has included: list[bool] = [];
    has amounts: list[str] = [];
    has pay_from: str = "";
    has pay_to: str = "";
    has pay_amount: str = "";

    async def load {
        try {
            view = await trip_view(id);
            if view.ok and len(included) != len(view.members) {
                included = [True for m in view.members];
                amounts = ["" for m in view.members];
                payer = view.members[0] if len(view.members) > 0 else "";
                pay_from = view.members[0] if len(view.members) > 0 else "";
                pay_to = view.members[1] if len(view.members) > 1 else "";
            }
        } except RemoteError as err {
            error = err.detail;
        }
        loaded = True;
    }

    async can with entry {
        await load();
    }

    def reset_form {
        editing = "";
        what = "";
        amount = "";
        mode = "equal";
        included = [True for m in view.members];
        amounts = ["" for m in view.members];
        payer = view.members[0] if len(view.members) > 0 else "";
    }

    def toggle(i: int) {
        included = [(not included[j]) if j == i else included[j] for j in range(len(included))];
    }

    def set_amount(i: int, text: str) {
        amounts = [text if j == i else amounts[j] for j in range(len(amounts))];
    }

    def start_edit(x: any) {
        editing = x.id;
        what = x.what;
        amount = x.amount;
        payer = x.payer;
        mode = "exact" if x.exact else "equal";
        included = [m in x.users for m in view.members];
        amounts = [x.amounts[x.users.index(m)] if m in x.users else "" for m in view.members];
        error = "";
        notice = "";
    }

    def start_payment(from_who: str, to_who: str, text: str) {
        pay_from = from_who;
        pay_to = to_who;
        pay_amount = text;
        error = "";
        notice = "";
    }

    async def save(e: any) {
        e.preventDefault();
        exact_map: dict[str, str] = {};
        among: list[str] = [];
        for i in range(len(view.members)) {
            exact_map[view.members[i]] = amounts[i];
            if included[i] {
                among.append(view.members[i]);
            }
        }
        try {
            if editing == "" {
                out = await add_expense(id, what, amount, payer, mode, among, exact_map);
            } else {
                out = await edit_expense(editing, what, amount, payer, mode, among, exact_map);
            }
            if out.ok {
                notice = "Saved.";
                reset_form();
                await load();
            } else {
                error = out.message;
            }
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async def delete_one(x: any) {
        try {
            out = await delete_expense(x.id);
            if out.ok {
                notice = "Deleted.";
                await load();
            } else {
                error = out.message;
            }
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async def pay(e: any) {
        e.preventDefault();
        try {
            out = await record_payment(id, pay_from, pay_to, pay_amount);
            if out.ok {
                notice = "Payment recorded.";
                pay_amount = "";
                await load();
            } else {
                error = out.message;
            }
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async def leave {
        try {
            out = await leave_trip(id);
            if out.ok {
                navigate("/");
            } else {
                error = out.message;
            }
        } except RemoteError as err {
            error = err.detail;
        }
    }

    return <div>
        <p><Link to="/">All trips</Link></p>
        {<section class="card"><p class="muted">Loading...</p></section>
            if not loaded
            else <span></span>}
        {<section class="card"><p class="error">{view.message}</p></section>
            if loaded and not view.ok
            else <span></span>}
        {<section class="card">
            <h2>{view.name} <span class="muted">{view.currency}</span></h2>
            <p>Invite code: <strong>{view.code}</strong>. Share it so friends can join.</p>
            <p>Your balance: <strong>{view.mine}</strong> {"(you can leave once this is 0.00)"
                    if view.mine_cents != 0
                    else "(you can leave the trip)"}</p>
            <button
                class="danger"
                disabled={view.mine_cents != 0}
                onClick={leave}
            >Leave trip</button>
        </section>
            if loaded and view.ok
            else <span></span>}
        {<section class="card">
            <h2>Balances</h2>
            <table>
                <thead>
                    <tr>
                        <th>Person</th>
                        <th class="num">Paid</th>
                        <th class="num">Share</th>
                        <th class="num">Payments</th>
                        <th class="num">Balance</th>
                    </tr>
                </thead>
                <tbody>
                    {[
                        <tr key={r.user}>
                            <td data-label="Person">{r.user}</td>
                            <td class="num" data-label="Paid">{r.paid}</td>
                            <td class="num" data-label="Share">{r.owes}</td>
                            <td class="num" data-label="Payments">{r.payments}</td>
                            <td class="num" data-label="Balance"><strong>{r.balance}</strong></td>
                        </tr>
                        for r in view.rows
                    ]}
                </tbody>
            </table>
            <p
                class="muted"
            >A plus sign means the person is owed money; a minus sign means they owe it.</p>
        </section>
            if loaded and view.ok
            else <span></span>}
        {<section class="card">
            <h2>Settle up</h2>
            {<p class="muted">Everyone is square.</p> if len(view.settle) == 0 else <span></span>}
            <ul class="plain">
                {[
                    <li key={t.payer + t.payee}>
                        <div class="row">
                            <span>{t.payer} pays {t.payee} <strong>{t.amount}</strong></span>
                            <button
                                class="quiet"
                                onClick={lambda { start_payment(t.payer, t.payee, t.amount); }}
                            >Record this payment</button>
                        </div>
                    </li>
                    for t in view.settle
                ]}
            </ul>
        </section>
            if loaded and view.ok
            else <span></span>}
        {<section class="card">
            <h2>Record a payment</h2>
            <form onSubmit={pay}>
                <label>From
                    <select
                        value={pay_from}
                        onChange={lambda (e: any) { pay_from = e.target.value; }}
                    >
                        {[<option key={m} value={m}>{m}</option> for m in view.members]}
                    </select></label>
                <label>To
                    <select value={pay_to} onChange={lambda (e: any) { pay_to = e.target.value; }}>
                        {[<option key={m} value={m}>{m}</option> for m in view.members]}
                    </select></label>
                <label>Amount
                    <input
                        inputMode="decimal"
                        value={pay_amount}
                        onInput={lambda (e: any) { pay_amount = e.target.value; }}
                    /></label>
                <button type="submit">Record payment</button>
            </form>
        </section>
            if loaded and view.ok
            else <span></span>}
        {<section class="card">
            <h2>{"Edit expense" if editing != "" else "Add an expense"}</h2>
            <form onSubmit={save}>
                <label>What was it for
                    <input
                        value={what}
                        onInput={lambda (e: any) { what = e.target.value; }}
                    /></label>
                <label>Amount
                    <input
                        inputMode="decimal"
                        value={amount}
                        onInput={lambda (e: any) { amount = e.target.value; }}
                    /></label>
                <label>Paid by
                    <select value={payer} onChange={lambda (e: any) { payer = e.target.value; }}>
                        {[<option key={m} value={m}>{m}</option> for m in view.members]}
                    </select></label>
                <fieldset>
                    <legend>How it is split</legend>
                    <label class="choice"><input
                            type="radio"
                            name="mode"
                            checked={mode == "equal"}
                            onChange={lambda { mode = "equal"; }}
                        /> Equally between those ticked</label>
                    <label class="choice"><input
                            type="radio"
                            name="mode"
                            checked={mode == "exact"}
                            onChange={lambda { mode = "exact"; }}
                        /> Exact amounts (leave a box empty to leave that person out)</label>
                </fieldset>
                <ul class="plain">
                    {[
                        <li key={view.members[i]}>
                            <label class="choice"><input
                                    type="checkbox"
                                    checked={included[i]}
                                    onChange={lambda { toggle(i); }}
                                /> {view.members[i]}</label>
                            <input
                                inputMode="decimal"
                                placeholder="exact amount"
                                value={amounts[i]}
                                onInput={lambda (e: any) { set_amount(i, e.target.value); }}
                            />
                        </li>
                        for i in range(len(view.members))
                    ]}
                </ul>
                <div class="row">
                    <button type="submit">
                        {"Save expense" if editing != "" else "Add expense"}
                    </button>
                    {<button
                        type="button"
                        class="quiet"
                        onClick={lambda { reset_form(); }}
                    >Cancel edit</button>
                        if editing != ""
                        else <span></span>}
                </div>
            </form>
            <p class="error">{error}</p>
            <p class="muted">{notice}</p>
        </section>
            if loaded and view.ok
            else <span></span>}
        {<section class="card">
            <h2>Expenses</h2>
            {<p class="muted">Nothing yet. Add the first one above.</p>
                if len(view.expenses) == 0
                else <span></span>}
            <ul class="plain">
                {[
                    <li key={x.id}>
                        <div class="row"><strong>{x.what}</strong><span>{x.amount}</span></div>
                        <div class="muted">Paid by {x.payer}. Split: {x.shares}</div>
                        <div class="row">
                            <button class="quiet" onClick={lambda { start_edit(x); }}>Edit</button>
                            <button
                                class="danger"
                                onClick={lambda { delete_one(x) }}
                            >Delete</button>
                        </div>
                    </li>
                    for x in view.expenses
                ]}
            </ul>
        </section>
            if loaded and view.ok
            else <span></span>}
        {<section class="card">
            <h2>Payments</h2>
            {<p class="muted">No payments yet.</p> if len(view.payments) == 0 else <span></span>}
            <ul class="plain">
                {[
                    <li key={p.id}>{p.payer} paid {p.payee} <strong>{p.amount}</strong></li>
                    for p in view.payments
                ]}
            </ul>
        </section>
            if loaded and view.ok
            else <span></span>}
        <p class="error">{error}</p>
        <p class="muted">{notice}</p>
    </div>;
}
