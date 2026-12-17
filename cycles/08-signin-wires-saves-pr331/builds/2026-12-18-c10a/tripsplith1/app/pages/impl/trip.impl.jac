impl page(id: str) -> JsxPage {
    has view: TripView = TripView(
        id="", name="", currency="", code="", mine="", members=[], settle=[], expenses=[]
    );
    has error: str = "";
    has editing: str = "";
    has what: str = "";
    has amount: str = "";
    has payer: str = "";
    has equal: bool = True;
    has picks: dict[str, bool] = {};
    has typed: dict[str, str] = {};
    has payFrom: str = "";
    has payTo: str = "";
    has payAmount: str = "";

    async def load {
        view = await trip_page(id);
    }

    def reset {
        editing = "";
        what = "";
        amount = "";
        payer = "";
        equal = True;
        picks = {};
        typed = {};
    }

    def begin(e: ExpenseLine) {
        newpicks: dict[str, bool] = {};
        newtyped: dict[str, str] = {};
        for s in e.shares {
            newpicks[s.id] = True;
            newtyped[s.id] = s.text;
        }
        editing = e.id;
        what = e.what;
        amount = e.text;
        payer = e.payer_id;
        equal = e.equal;
        picks = newpicks;
        typed = newtyped;
        error = "";
    }

    def flip(mid: str) {
        nxt: dict[str, bool] = {};
        for m in view.members {
            nxt[m.id] = picks.get(m.id, True);
        }
        nxt[mid] = not nxt[mid];
        picks = nxt;
    }

    def retype(mid: str, text: str) {
        nxt: dict[str, str] = {};
        for k in typed {
            nxt[k] = typed[k];
        }
        nxt[mid] = text;
        typed = nxt;
    }

    async def save(e: any) {
        e.preventDefault();
        error = "";
        shares: dict[str, str] = {};
        for m in view.members {
            if picks.get(m.id, True) {
                shares[m.id] = "" if equal else typed.get(m.id, "");
            }
        }
        try {
            await save_expense(
                id, editing, what, amount, payer if payer != "" else view.mine, equal, shares
            );
            reset();
            await load();
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async def remove(eid: str) {
        error = "";
        try {
            await delete_expense(id, eid);
            if editing == eid {
                reset();
            }
            await load();
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async def settleUp(s: Settlement) {
        error = "";
        try {
            await record_payment(id, s.payer_id, s.payee_id, s.text);
            await load();
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async def recordPayment(e: any) {
        e.preventDefault();
        error = "";
        if payTo == "" {
            error = "Choose who is paid.";
            return;
        }
        try {
            await record_payment(id, payFrom if payFrom != "" else view.mine, payTo, payAmount);
            payAmount = "";
            await load();
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async def leave {
        error = "";
        try {
            await leave_trip(id);
            window.location.assign("/");
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async can with entry {
        try {
            await load();
        } except RemoteError as err {
            error = err.detail;
        }
    }

    return <section>
        <p class="crumbs"><Link to="/">All trips</Link></p>
        <h1>{view.name}</h1>
        <p class="meta">Currency {view.currency}, invite code <strong class="code">
                {view.code}
            </strong></p>
        <p class="error">{error}</p>
        <h2>Members</h2>
        <ul class="list">
            {[
                <li class="card">
                    <span class="item">{m.name}{" (you)" if m.id == view.mine else ""}</span>
                    <span class="meta">paid {m.paid} · owed {m.owed} · {m.status}</span>
                </li>
                for m in view.members
            ]}
        </ul>
        <h2>Settle up</h2>
        {"" if view.settle else <p class="lede">Everyone is settled up.</p>}
        <ul class="list">
            {[
                <li class="card row">
                    <span class="item">{s.payer} pays {s.payee} <strong
                            class="amount"
                        >{s.text} {view.currency}</strong></span>
                    <button class="ghost" onClick={lambda { settleUp(s) }}>Mark paid</button>
                </li>
                for s in view.settle
            ]}
        </ul>
        <h2>Expenses and payments</h2>
        {"" if view.expenses else <p class="lede">No expenses yet.</p>}
        <ul class="list">
            {[
                <li class="card">
                    <span class="item">{(e.payer + " paid " + e.shares[0].name)
                            if e.payment
                            else e.what} <strong
                            class="amount"
                        >{e.text} {view.currency}</strong></span>
                    <span class="meta">
                        {("Payment on " + e.when)
                            if e.payment
                            else (
                                "paid by "
                                + e.payer
                                + " on "
                                + e.when
                                + ", split "
                                + ("equally" if e.equal else "exactly")
                            )}
                    </span>
                    {""
                        if e.payment
                        else <span class="meta">
                            {", ".join([s.name + " " + s.text for s in e.shares])}
                        </span>}
                    <span class="row">
                        {""
                            if e.payment
                            else <button class="ghost" onClick={lambda { begin(e); }}>Edit</button>}
                        <button class="danger" onClick={lambda { remove(e.id) }}>Delete</button>
                    </span>
                </li>
                for e in view.expenses
            ]}
        </ul>
        <form class="card stack" onSubmit={save}>
            <h2>{"Change expense" if editing != "" else "Add an expense"}</h2>
            <label>What was it for<input
                    value={what}
                    onInput={lambda (e: any) { what = e.target.value; }}
                    required
                /></label>
            <label>Amount ({view.currency})<input
                    inputmode="decimal"
                    placeholder="0.00"
                    value={amount}
                    onInput={lambda (e: any) { amount = e.target.value; }}
                    required
                /></label>
            <label>Paid by
                <select
                    value={payer if payer != "" else view.mine}
                    onChange={lambda (e: any) { payer = e.target.value; }}
                >{[<option value={m.id}>{m.name}</option> for m in view.members]}</select></label>
            <div class="row">
                <span class="meta">Split</span>
                <button
                    type="button"
                    class={"tab on" if equal else "tab"}
                    onClick={lambda { equal = True; }}
                >Equally</button>
                <button
                    type="button"
                    class={"tab on" if not equal else "tab"}
                    onClick={lambda { equal = False; }}
                >Exact amounts</button>
            </div>
            <ul class="list">
                {[
                    <li class="card row">
                        <label class="check">
                            <input
                                type="checkbox"
                                checked={picks.get(m.id, True)}
                                onChange={lambda { flip(m.id) }}
                            />
                            {m.name}
                        </label>
                        {<input
                            inputmode="decimal"
                            placeholder="0.00"
                            value={typed.get(m.id, "")}
                            onInput={lambda (e: any) { retype(m.id, e.target.value); }}
                        />
                            if not equal
                            else ""}
                    </li>
                    for m in view.members
                ]}
            </ul>
            <div class="row">
                <button type="submit">{"Save expense" if editing != "" else "Add expense"}</button>
                {<button type="button" class="ghost" onClick={lambda { reset(); }}>Cancel</button>
                    if editing != ""
                    else ""}
            </div>
        </form>
        <form class="card stack" onSubmit={recordPayment}>
            <h2>Record a payment</h2>
            <label>From
                <select
                    value={payFrom if payFrom != "" else view.mine}
                    onChange={lambda (e: any) { payFrom = e.target.value; }}
                >{[<option value={m.id}>{m.name}</option> for m in view.members]}</select></label>
            <label>To
                <select value={payTo} onChange={lambda (e: any) { payTo = e.target.value; }}>
                    <option value="">Choose a person</option>
                    {[<option value={m.id}>{m.name}</option> for m in view.members]}
                </select></label>
            <label>Amount ({view.currency})<input
                    inputmode="decimal"
                    placeholder="0.00"
                    value={payAmount}
                    onInput={lambda (e: any) { payAmount = e.target.value; }}
                    required
                /></label>
            <button type="submit">Record payment</button>
        </form>
        <button class="ghost leave" onClick={lambda { leave() }}>Leave trip</button>
    </section>;
}
