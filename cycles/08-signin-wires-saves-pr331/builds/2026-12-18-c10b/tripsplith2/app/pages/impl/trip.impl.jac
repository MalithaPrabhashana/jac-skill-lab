impl page(id: str) -> JsxPage {
    has view: any = None;
    has error: str = "";
    has signed: bool = False;
    has ready: bool = False;
    has editing: str = "";
    has what: str = "";
    has amount: str = "";
    has payer: str = "";
    has shared: list[str] = [];
    has split: str = "equal";
    has amounts: dict[str, str] = {};
    has pay_from: str = "";
    has pay_to: str = "";
    has pay_amount: str = "";

    def reset_form {
        editing = "";
        what = "";
        amount = "";
        split = "equal";
        amounts = {};
        if view is not None {
            payer = view.me;
            shared = [m.username for m in view.members];
        }
    }

    def reset_payment {
        pay_amount = "";
        if view is not None {
            pay_from = view.me;
            others = [m.username for m in view.members if m.username != view.me];
            pay_to = others[0] if others else view.me;
        }
    }

    async def load {
        try {
            view = await trip_detail(id);
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async can with entry {
        signed = await signed_in();
        if signed {
            await load();
            reset_form();
            reset_payment();
        }
        ready = True;
    }

    def toggle(u: str) {
        if u in shared {
            shared = [x for x in shared if x != u];
        } else {
            shared = shared + [u];
        }
    }

    def set_amount(u: str, text: str) {
        nxt = dict(amounts);
        nxt[u] = text;
        amounts = nxt;
    }

    def start_edit(x: any) {
        error = "";
        editing = x.id;
        what = x.what;
        amount = cents_text(x.cents);
        payer = x.payer;
        shared = [s.username for s in x.shares];
        split = "exact";
        nxt: dict[str, str] = {};
        for s in x.shares {
            nxt[s.username] = cents_text(s.cents);
        }
        amounts = nxt;
    }

    def share_box(u: str) -> JsxElement {
        return <label class="check" key={u}>
            <input type="checkbox" checked={u in shared} onChange={lambda { toggle(u) }} />
            <span>{shown_as(u)}</span>
        </label>;
    }

    def exact_field(u: str) -> JsxElement {
        return <div key={u}>
            <label for={"amt-" + u}>{shown_as(u)}</label>
            <input
                id={"amt-" + u}
                inputMode="decimal"
                value={amounts.get(u, "")}
                onInput={lambda (e: any) { set_amount(u, e.target.value); }}
            />
        </div>;
    }

    def member_option(m: any) -> JsxElement {
        return <option key={m.username} value={m.username}>{shown_as(m.username)}</option>;
    }

    def balance_row(b: any) -> JsxElement {
        tone = "good" if b.balance > 0 else ("bad" if b.balance < 0 else "");
        return <div class="between" key={b.username}>
            <span>{shown_as(b.username)}</span>
            <span class="muted num">paid {cents_text(b.paid)} · owes {cents_text(b.owed)}</span>
            <strong class={"num " + tone}>{cents_text(b.balance)}</strong>
        </div>;
    }

    def transfer_row(t: any) -> JsxElement {
        return <div class="between" key={t.payer + ">" + t.payee}>
            <span>{shown_as(t.payer)} pays {shown_as(t.payee)}</span>
            <strong class="num">{cents_text(t.cents)}</strong>
        </div>;
    }

    def expense_item(x: any) -> JsxElement {
        return <div class="between" key={x.id}>
            <div>
                {<strong>Payment</strong> if x.kind == "payment" else <strong>{x.what}</strong>}
                {<div class="muted">{shown_as(x.payer)} paid {shown_as(
                        x.shares[0].username
                    )} {cents_text(x.cents)}</div>
                    if x.kind == "payment"
                    else <div class="muted">{shown_as(x.payer)} paid {cents_text(
                            x.cents
                        )} · {", ".join([
                            shown_as(s.username) + " " + cents_text(s.cents)
                            for s in x.shares
                        ])}</div>}
            </div>
            <div class="row">
                {<button type="button" onClick={lambda { start_edit(x) }}>Edit</button>
                    if x.kind == "expense"
                    else <span></span>}
                <button type="button" class="danger" onClick={lambda { drop(x.id) }}>Delete</button>
            </div>
        </div>;
    }

    async def save(e: any) {
        e.preventDefault();
        error = "";
        try {
            exact: list[str] = [];
            if split == "exact" {
                exact = [amounts.get(u, "") for u in shared];
            }
            if editing == "" {
                await add_expense(id, what, amount, payer, shared, exact);
            } else {
                await edit_expense(id, editing, what, amount, payer, shared, exact);
            }
            await load();
            reset_form();
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async def pay(e: any) {
        e.preventDefault();
        error = "";
        try {
            await record_payment(id, pay_from, pay_to, pay_amount);
            await load();
            reset_payment();
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async def drop(expense_id: str) {
        error = "";
        try {
            await delete_expense(id, expense_id);
            await load();
            reset_form();
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async def leave {
        error = "";
        try {
            await leave_trip(id);
            navigate("/");
        } except RemoteError as err {
            error = err.detail;
        }
    }

    return <section>
        {<p class="bad">{error}</p> if error != "" else <span></span>}
        {<div>
            <div class="card">
                <h2>{view.name}</h2>
                <p class="muted">{view.currency} · invite code <span class="code">
                        {view.code}
                    </span></p>
                <h2 class="mt">Balances</h2>
                {[balance_row(b) for b in view.balances]}
                <h2 class="mt">Settle up</h2>
                {[transfer_row(t) for t in view.settle]}
                {<p class="muted">Everyone is square.</p>
                    if len(view.settle) == 0
                    else <span></span>}
            </div>
            <div class="card">
                <h2>Record a payment</h2>
                <form onSubmit={pay}>
                    <label for="pay-from">From</label>
                    <select
                        id="pay-from"
                        value={pay_from}
                        onChange={lambda (e: any) { pay_from = e.target.value; }}
                    >{[member_option(m) for m in view.members]}</select>
                    <label for="pay-to">To</label>
                    <select
                        id="pay-to"
                        value={pay_to}
                        onChange={lambda (e: any) { pay_to = e.target.value; }}
                    >{[member_option(m) for m in view.members]}</select>
                    <label for="pay-amount">Amount in {view.currency}</label>
                    <input
                        id="pay-amount"
                        inputMode="decimal"
                        value={pay_amount}
                        onInput={lambda (e: any) { pay_amount = e.target.value; }}
                    />
                    <div class="row mt">
                        <button class="primary" type="submit">Record payment</button>
                    </div>
                </form>
            </div>
            <div class="card">
                <h2>{"Edit expense" if editing != "" else "Add an expense"}</h2>
                <form onSubmit={save}>
                    <label for="what">For</label>
                    <input
                        id="what"
                        value={what}
                        onInput={lambda (e: any) { what = e.target.value; }}
                    />
                    <label for="amount">Amount in {view.currency}</label>
                    <input
                        id="amount"
                        inputMode="decimal"
                        value={amount}
                        onInput={lambda (e: any) { amount = e.target.value; }}
                    />
                    <label for="payer">Paid by</label>
                    <select
                        id="payer"
                        value={payer}
                        onChange={lambda (e: any) { payer = e.target.value; }}
                    >{[member_option(m) for m in view.members]}</select>
                    <label>Shared by</label>
                    {[share_box(m.username) for m in view.members]}
                    <label>How to split</label>
                    <div class="row">
                        <button
                            type="button"
                            class={"primary" if split == "equal" else ""}
                            onClick={lambda { split = "equal"; }}
                        >Equally</button>
                        <button
                            type="button"
                            class={"primary" if split == "exact" else ""}
                            onClick={lambda { split = "exact"; }}
                        >Exact amounts</button>
                    </div>
                    {[exact_field(m.username) for m in view.members if m.username in shared]
                        if split == "exact"
                        else <span></span>}
                    <div class="row mt">
                        <button class="primary" type="submit">
                            {"Save changes" if editing != "" else "Add expense"}
                        </button>
                        {<button type="button" onClick={lambda { reset_form() }}>Cancel</button>
                            if editing != ""
                            else <span></span>}
                    </div>
                </form>
            </div>
            <div class="card">
                <h2>Expenses</h2>
                {[expense_item(x) for x in view.expenses]}
                {<p class="muted">No expenses yet.</p>
                    if len(view.expenses) == 0
                    else <span></span>}
            </div>
            <div class="card">
                <h2>Leave</h2>
                <button
                    class="danger"
                    disabled={not view.can_leave}
                    onClick={leave}
                >Leave trip</button>
                {<p class="muted">You can leave once your balance in this trip is zero.</p>
                    if not view.can_leave
                    else <span></span>}
            </div>
        </div>
            if view is not None
            else <p class="muted">
                {"Sign in on the home page to see this trip."
                    if ready and not signed
                    else "Loading…"}
            </p>}
        <p><Link to="/">Back to your trips</Link></p>
    </section>;
}
