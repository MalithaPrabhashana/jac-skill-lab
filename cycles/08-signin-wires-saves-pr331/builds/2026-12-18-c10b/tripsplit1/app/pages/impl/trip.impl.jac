impl page(id: str) -> JsxPage {
    has data: TripView | None = None;
    has said: str = "";
    has leave_said: str = "";
    has list_said: str = "";
    has editing: str = "";
    has stamp: int = 0;
    has pay_from: str = "";
    has pay_to: str = "";
    has pay_amount: str = "";
    has pay_said: str = "";

    async def load {
        try {
            data = await open_trip(id);
            said = "";
        } except RemoteError as err {
            said = str(err.detail);
        }
    }

    async can with [stamp] entry {
        await load();
    }

    def finish {
        editing = "";
        stamp = stamp + 1;
    }

    async def leave {
        leave_said = "";
        if not window.confirm("Leave this trip?") {
            return;
        }
        try {
            await leave_trip(id);
            navigate("/");
        } except RemoteError as err {
            leave_said = str(err.detail);
        }
    }

    async def drop(entry_id: str, label: str) {
        list_said = "";
        if not window.confirm("Delete " + label + "?") {
            return;
        }
        try {
            await delete_entry(id, entry_id);
            finish();
        } except RemoteError as err {
            list_said = str(err.detail);
        }
    }

    async def settle_one(from_id: str, to_id: str, amount: str, label: str) {
        pay_said = "";
        if not window.confirm("Record that " + label + "?") {
            return;
        }
        try {
            await pay(id, from_id, to_id, amount);
            finish();
        } except RemoteError as err {
            pay_said = str(err.detail);
        }
    }

    async def record(e: any) {
        e.preventDefault();
        pay_said = "";
        if pay_from == "" or pay_to == "" {
            pay_said = "Pick who paid and who was paid.";
            return;
        }
        try {
            await pay(id, pay_from, pay_to, pay_amount);
            pay_from = "";
            pay_to = "";
            pay_amount = "";
            finish();
        } except RemoteError as err {
            pay_said = str(err.detail);
        }
    }

    members = data.members if data is not None else [];
    plan = data.settle if data is not None else [];
    entries = data.entries if data is not None else [];
    me_id = data.me_id if data is not None else "";

    return <main>
        <p class="small"><Link to="/">← All trips</Link></p>
        {<p class="error" role="alert">{said}</p> if said != "" else None}
        {<section class="trip-head">
            <h1>{data.name}</h1>
            <p class="muted">{data.currency} · invite code <span class="code">{data.code}</span></p>
        </section>
            if data is not None
            else None}
        {<div class="grid2 trip-grid">
            <div class="stack side">
                <section class="card stack o-bal" aria-labelledby="bal-h">
                    <h2 id="bal-h">Members and balances</h2>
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
                                    <td class="person">{m.name}{" (you)" if m.is_me else ""}</td>
                                    <td class="amount">{m.paid}</td>
                                    <td class="amount">{m.share}</td>
                                    <td
                                        class={"amount " + ("owe" if m.balance_cents < 0 else ("get" if m.balance_cents > 0 else ""))}
                                    >{m.balance}</td>
                                </tr>
                                for m in members
                            ]}
                        </tbody>
                    </table>
                    <p
                        class="muted small"
                    >Paid and Owes include payments between members. A positive balance is owed to them.</p>
                    <div class="row between">
                        <p class="muted small">Share the invite code so friends can join.</p>
                        <button
                            type="button"
                            class="ghost danger small"
                            onClick={leave}
                        >Leave trip</button>
                    </div>
                    <p class="error" role="alert">{leave_said}</p>
                </section>
                <section class="card stack o-settle" aria-labelledby="settle-h">
                    <h2 id="settle-h">Settle up</h2>
                    {<p class="empty">Everyone is settled up.</p> if len(plan) == 0 else None}
                    <ul class="list settle">
                        {[
                            <li>
                                <span><strong>{p.from_name}</strong> pays <strong>
                                        {p.to_name}
                                    </strong> <span class="amount">{p.amount}</span></span>
                                <button
                                    type="button"
                                    class="small"
                                    onClick={lambda { settle_one(p.from_id, p.to_id, p.amount, p.from_name + " paid " + p.to_name + " " + p.amount) }}
                                >Record</button>
                            </li>
                            for p in plan
                        ]}
                    </ul>
                    <p class="error" role="alert">{pay_said}</p>
                </section>
                <form class="card stack o-pay" onSubmit={record} aria-labelledby="pay-h">
                    <h2 id="pay-h">Record a payment</h2>
                    <div class="row">
                        <label class="field grow">
                            <span>From</span>
                            <select
                                name="pay-from"
                                value={pay_from}
                                onChange={lambda (e: any) { pay_from = e.target.value; }}
                            >
                                <option value="">Choose…</option>
                                {[<option value={m.id}>{m.name}</option> for m in members]}
                            </select>
                        </label>
                        <label class="field grow">
                            <span>To</span>
                            <select
                                name="pay-to"
                                value={pay_to}
                                onChange={lambda (e: any) { pay_to = e.target.value; }}
                            >
                                <option value="">Choose…</option>
                                {[<option value={m.id}>{m.name}</option> for m in members]}
                            </select>
                        </label>
                    </div>
                    <label class="field">
                        <span>Amount</span>
                        <input
                            type="text"
                            name="pay-amount"
                            inputmode="decimal"
                            placeholder="0.00"
                            required
                            value={pay_amount}
                            onInput={lambda (e: any) { pay_amount = e.target.value; }}
                        />
                    </label>
                    <button type="submit">Record payment</button>
                </form>
            </div>
            <div class="stack main-col">
                <div class="o-add">
                    {<ExpenseForm
                        trip_id={id}
                        members={members}
                        me_id={me_id}
                        item={None}
                        done={finish}
                    />
                        if editing == "new"
                        else <button
                            type="button"
                            class="primary"
                            onClick={lambda { editing = "new"; }}
                        >Add an expense</button>}
                </div>
                <section class="card stack o-exp" aria-labelledby="exp-h">
                    <h2 id="exp-h">Expenses</h2>
                    <p class="error" role="alert">{list_said}</p>
                    {<p class="empty">No expenses yet.</p> if len(entries) == 0 else None}
                    <ul class="list">
                        {[
                            <li>
                                {<ExpenseForm
                                    trip_id={id}
                                    members={members}
                                    me_id={me_id}
                                    item={e}
                                    done={finish}
                                />
                                    if editing == e.id
                                    else <div class="expense">
                                        <div class="top">
                                            <span class="what">
                                                {e.what}
                                                {<span class="tag">exact</span>
                                                    if e.exact and e.kind == "expense"
                                                    else None}
                                            </span>
                                            <span class="amount">{e.amount}</span>
                                        </div>
                                        <span class="meta">
                                            {(e.payer_name + " paid · " + e.day)
                                                if e.kind == "expense"
                                                else (
                                                    e.payer_name
                                                    + " paid "
                                                    + ", ".join([s.name for s in e.shares])
                                                    + " · "
                                                    + e.day
                                                )}
                                        </span>
                                        {<span class="meta">
                                            {"Shared by "
                                                + ", ".join([
                                                    s.name + " " + s.amount
                                                    for s in e.shares
                                                ])}
                                        </span>
                                            if e.kind == "expense"
                                            else None}
                                        <div class="actions">
                                            {<button
                                                type="button"
                                                class="ghost small"
                                                onClick={lambda { editing = e.id; }}
                                            >Edit</button>
                                                if e.kind == "expense"
                                                else None}
                                            <button
                                                type="button"
                                                class="ghost danger small"
                                                onClick={lambda { drop(e.id, e.what) }}
                                            >Delete</button>
                                        </div>
                                    </div>}
                            </li>
                            for e in entries
                        ]}
                    </ul>
                </section>
            </div>
        </div>
            if data is not None
            else None}
    </main>;
}
