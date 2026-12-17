impl standing(cents: int) -> str {
    return "owed " + show_cents(cents)
        if cents > 0
        else ("owes " + show_cents(-cents) if cents < 0 else "settled");
}

impl page(id: str) -> JsxPage {
    has trip: TripView | None = None;
    has missing: str = "";
    has problem: str = "";
    has leave_problem: str = "";
    has adding: bool = False;
    has editing: str = "";
    has pay_from: str = "";
    has pay_to: str = "";
    has pay_amount: str = "";
    has pay_problem: str = "";
    has busy: bool = False;

    me = ([m.id for m in trip.members if m.me] + [""])[0] if trip is not None else "";
    sender = pay_from if pay_from != "" else me;
    payee = pay_to
        if pay_to != ""
        else ([m.id for m in trip.members if m.id != sender] + [""])[0] if trip is not None else "";

    async def load {
        try {
            got: TripView = await trip_view(id);
            trip = got;
        } except RemoteError as err {
            missing = err.detail;
        }
    }

    async can with entry {
        await load();
    }

    def shown(v: TripView) {
        trip = v;
        adding = False;
        editing = "";
    }

    async def drop(x: ExpenseLine) {
        if not window.confirm(f"Delete the expense \"{x.what}\"?") {
            return;
        }
        problem = "";
        try {
            v: TripView = await delete_expense(id, x.id);
            trip = v;
        } except RemoteError as err {
            problem = err.detail;
        }
    }

    async def pay(from_id: str, to_id: str, amount: str) {
        busy = True;
        pay_problem = "";
        try {
            v: TripView = await record_payment(id, from_id, to_id, amount);
            trip = v;
            pay_amount = "";
        } except RemoteError as err {
            pay_problem = err.detail;
        }
        busy = False;
    }

    async def pay_form(e: any) {
        e.preventDefault();
        await pay(sender, payee, pay_amount);
    }

    async def unpay(x: PaymentLine) {
        if not window.confirm(
            f"Delete the payment of {show_cents(x.cents)} from {x.from_name} to {x.to_name}?"
        ) {
            return;
        }
        pay_problem = "";
        try {
            v: TripView = await delete_payment(id, x.id);
            trip = v;
        } except RemoteError as err {
            pay_problem = err.detail;
        }
    }

    async def quit {
        leave_problem = "";
        try {
            await leave_trip(id);
            navigate("/");
        } except RemoteError as err {
            leave_problem = err.detail;
        }
    }

    return <Shell>
        {<section class="card"><p>{missing}</p><Link to="/">Back to your trips</Link></section>
            if missing != ""
            else None}
        {<div>
            <div class="trip-head">
                <h1>{trip.name}</h1>
                <span class="muted">{trip.currency} · invite code <span class="code">
                        {trip.code}
                    </span></span>
            </div>
            <p class="error" role="alert">{problem}</p>
            <div class="trip-grid">
                <section class="card area-balances">
                    <h2>Balances</h2>
                    <ul class="list">
                        {[
                            <li class="balance-row">
                                <div>
                                    <strong>
                                        {b.name}
                                        {" (you)" if b.me else ""}
                                        {"" if b.member else " (left)"}
                                    </strong>
                                    <span class="meta">paid {show_cents(b.paid)} · owes {show_cents(
                                            b.share
                                        )}{" · sent " + show_cents(b.sent)
                                            if b.sent > 0
                                            else ""}{" · received " + show_cents(b.received)
                                            if b.received > 0
                                            else ""}</span>
                                </div>
                                <span
                                    class={"amount " + ("owed" if b.balance > 0 else ("owe" if b.balance < 0 else "muted"))}
                                >
                                    {("+" if b.balance > 0 else "") + show_cents(b.balance)}
                                    <span class="standing">{standing(b.balance)}</span>
                                </span>
                            </li>
                            for b in trip.balances
                        ]}
                    </ul>
                </section>
                <section class="card area-settle">
                    <h2>Settle up</h2>
                    <p class="empty">
                        {"Everyone is settled up." if len(trip.settle) == 0 else ""}
                    </p>
                    <ul class="list">
                        {[
                            <li class="settle-row">
                                <span><strong>{t.from_name}</strong> pays <strong>
                                        {t.to_name}
                                    </strong> <span class="amount">{show_cents(
                                            t.cents
                                        )} {trip.currency}</span></span>
                                <button
                                    type="button"
                                    class="ghost small"
                                    disabled={busy}
                                    onClick={lambda { pay(t.from_id, t.to_id, show_cents(t.cents)) }}
                                >Record</button>
                            </li>
                            for t in trip.settle
                        ]}
                    </ul>
                    <form class="pay-form" onSubmit={pay_form}>
                        <h3>Record a payment</h3>
                        <div class="row">
                            <div class="grow">
                                <label for="pay-from">From</label>
                                <select
                                    id="pay-from"
                                    value={sender}
                                    onChange={lambda (e: any) { pay_from = e.target.value; }}
                                >
                                    {[
                                        <option value={m.id} selected={m.id == sender}>
                                            {m.name}
                                        </option>
                                        for m in trip.members
                                    ]}
                                </select>
                            </div>
                            <div class="grow">
                                <label for="pay-to">To</label>
                                <select
                                    id="pay-to"
                                    value={payee}
                                    onChange={lambda (e: any) { pay_to = e.target.value; }}
                                >
                                    {[
                                        <option value={m.id} selected={m.id == payee}>
                                            {m.name}
                                        </option>
                                        for m in trip.members
                                    ]}
                                </select>
                            </div>
                            <div class="grow">
                                <label for="pay-amount">Amount</label>
                                <input
                                    id="pay-amount"
                                    inputmode="decimal"
                                    placeholder="0.00"
                                    value={pay_amount}
                                    onInput={lambda (e: any) { pay_amount = e.target.value; }}
                                />
                            </div>
                        </div>
                        <p class="error" role="alert">{pay_problem}</p>
                        <div class="actions">
                            <button type="submit" disabled={busy}>Record payment</button>
                        </div>
                    </form>
                    {<div>
                        <h3>Payments</h3>
                        <ul class="list">
                            {[
                                <li class="settle-row">
                                    <span>{x.from_name} paid {x.to_name} <span
                                            class="amount"
                                        >{show_cents(x.cents)} {trip.currency}</span> <span
                                            class="muted"
                                        >· {new(
                                                Date, x.made * 1000
                                            ).toLocaleDateString()}</span></span>
                                    <button
                                        type="button"
                                        class="danger small"
                                        onClick={lambda { unpay(x) }}
                                    >Delete</button>
                                </li>
                                for x in trip.payments
                            ]}
                        </ul>
                    </div>
                        if len(trip.payments) > 0
                        else None}
                </section>
                <section class="card area-expenses">
                    <div class="section-head">
                        <h2>Expenses</h2>
                        {<button
                            type="button"
                            onClick={lambda {
                                adding = True;
                                editing = "";
                            }}
                        >Add expense</button>
                            if not adding
                            else None}
                    </div>
                    {<ExpenseForm
                        trip={id}
                        members={trip.members}
                        me={me}
                        start={None}
                        done={shown}
                        cancel={lambda { adding = False; }}
                    />
                        if adding
                        else None}
                    <p class="empty">
                        {"No expenses yet." if len(trip.expenses) == 0 and not adding else ""}
                    </p>
                    <ul class="list">
                        {[
                            <li>
                                {<ExpenseForm
                                    trip={id}
                                    members={trip.members}
                                    me={me}
                                    start={x}
                                    done={shown}
                                    cancel={lambda { editing = ""; }}
                                />
                                    if editing == x.id
                                    else <div class="expense">
                                        <span class="what">{x.what}</span>
                                        <span class="amount">{show_cents(
                                                x.cents
                                            )} {trip.currency}</span>
                                        <span class="meta">{x.payer_name} paid · {new(
                                                Date, x.made * 1000
                                            ).toLocaleDateString()} · {"exact shares"
                                                if x.exact
                                                else "split equally"}: {", ".join([
                                                s.name + " " + show_cents(s.cents)
                                                for s in x.shares
                                            ])}</span>
                                        <div class="actions">
                                            <button
                                                type="button"
                                                class="ghost small"
                                                onClick={lambda {
                                                    editing = x.id;
                                                    adding = False;
                                                }}
                                            >Edit</button>
                                            <button
                                                type="button"
                                                class="danger small"
                                                onClick={lambda { drop(x) }}
                                            >Delete</button>
                                        </div>
                                    </div>}
                            </li>
                            for x in trip.expenses
                        ]}
                    </ul>
                </section>
                <section class="card area-members">
                    <h2>Members</h2>
                    <ul class="list">
                        {[<li>{m.name}{" (you)" if m.me else ""}</li> for m in trip.members]}
                    </ul>
                    <p class="hint">Anyone who enters the invite code <span class="code">
                            {trip.code}
                        </span> joins the trip. You can leave once your balance is 0.00.</p>
                    <p class="error" role="alert">{leave_problem}</p>
                    <button type="button" class="danger" onClick={quit}>Leave trip</button>
                </section>
            </div>
        </div>
            if trip is not None
            else None}
    </Shell>;
}
