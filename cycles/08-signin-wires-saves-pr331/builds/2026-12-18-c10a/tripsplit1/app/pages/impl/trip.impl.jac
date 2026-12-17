impl page(id: str) -> JsxPage {
    has trip: TripView | None = None,
        missing: str = "",
        said: str = "",
        adding: bool = False,
        editing: str = "",
        pay_from: str = "",
        pay_to: str = "",
        pay_amount: str = "",
        pay_said: str = "",
        busy: bool = False;

    async def load {
        try {
            trip = await get_trip(id);
        } except RemoteError as err {
            missing = err.detail;
        }
    }

    async can with entry {
        if not await signed_in() {
            navigate("/signin");
        } else {
            await load();
        }
    }

    async def saved {
        adding = False;
        editing = "";
        await load();
    }

    async def leave(e: any) {
        if not window.confirm("Leave this trip? You can join again with its invite code.") {
            return;
        }
        try {
            await leave_trip(id);
            navigate("/");
        } except RemoteError as err {
            said = err.detail;
        }
    }

    async def pay(e: any) {
        e.preventDefault();
        if trip is None {
            return;
        }
        others = [m.id for m in trip.members if m.id != trip.me];
        source = pay_from if pay_from != "" else trip.me;
        target = pay_to if pay_to != "" else (others[0] if others else trip.me);
        if source == target {
            pay_said = "A payment goes from one member to another.";
            return;
        }
        if cents_or(pay_amount, -1) <= 0 {
            pay_said = "Enter an amount, such as 12.50.";
            return;
        }
        busy = True;
        try {
            await add_payment(id, source, target, pay_amount);
            pay_amount = "";
            pay_said = "";
            busy = False;
            await load();
        } except RemoteError as err {
            busy = False;
            pay_said = err.detail;
        }
    }

    async def settle_one(t: Transfer) {
        if not window.confirm(
            f"Record that {t.from_email} paid {t.to_email} {fmt_cents(t.cents)}?"
        ) {
            return;
        }
        try {
            await add_payment(id, t.from_id, t.to_id, fmt_cents(t.cents));
            await load();
        } except RemoteError as err {
            said = err.detail;
        }
    }

    async def unpay(payment_id: str) {
        if not window.confirm("Delete this payment?") {
            return;
        }
        try {
            await delete_payment(payment_id);
            await load();
        } except RemoteError as err {
            said = err.detail;
        }
    }

    async def remove(expense_id: str) {
        if not window.confirm("Delete this expense?") {
            return;
        }
        try {
            await delete_expense(expense_id);
            await load();
        } except RemoteError as err {
            said = err.detail;
        }
    }

    return <section class="stack">
        <Link to="/">← All trips</Link>
        {(
            <div class="card"><p class="error">{missing}</p></div>
                if missing != ""
                else <p class="muted">Loading…</p>
                    if trip is None
                    else <div class="stack">
                        <div class="spread">
                            <h1>{trip.name}</h1>
                            <span class="muted">{"Amounts in " + trip.currency}</span>
                        </div>
                        <p class="error" role="alert">{said}</p>
                        <div class="grid">
                            <div class="stack">
                                <div class="card">
                                    {(
                                        <div class="stack">
                                            <h2>Add an expense</h2>
                                            <ExpenseForm
                                                trip_id={trip.id}
                                                members={trip.members}
                                                me={trip.me}
                                                start={None}
                                                onDone={saved}
                                                onCancel={lambda { adding = False; }}
                                            />
                                        </div>
                                            if adding
                                            else <button
                                                type="button"
                                                class="primary wide"
                                                onClick={lambda {
                                                    adding = True;
                                                    editing = "";
                                                }}
                                            >+ Add an expense</button>
                                    )}
                                </div>
                                <div class="card">
                                    <h2>Expenses</h2>
                                    {(
                                        <p class="muted">No expenses yet.</p>
                                            if len(trip.expenses) == 0
                                            else <ul class="list">
                                                {[
                                                    <li>
                                                        {(
                                                            <ExpenseForm
                                                                trip_id={trip.id}
                                                                members={trip.members}
                                                                me={trip.me}
                                                                start={x}
                                                                onDone={saved}
                                                                onCancel={lambda { editing = ""; }}
                                                            />
                                                                if editing == x.id
                                                                else <div>
                                                                    <div class="spread">
                                                                        <strong>{x.what}</strong>
                                                                        <span class="amount">
                                                                            {fmt_cents(x.cents)}
                                                                        </span>
                                                                    </div>
                                                                    <div class="expense-meta">
                                                                        {f"{x.payer_email} paid · "
                                                                            f"{new(Date, x.made * 1000).toLocaleDateString()}"}
                                                                    </div>
                                                                    <div class="expense-meta">
                                                                        {(
                                                                            (
                                                                                "Shared equally by "
                                                                                    if x.split
                                                                                        == "equal"
                                                                                    else "Shared "
                                                                                        "as "
                                                                            )
                                                                            + ", ".join([
                                                                                f"{s.email} "
                                                                                f"{fmt_cents(s.cents)}"
                                                                                for s in x.shares
                                                                            ])
                                                                        )}
                                                                    </div>
                                                                    <div class="actions small">
                                                                        <button
                                                                            type="button"
                                                                            onClick={lambda {
                                                                                editing = x.id;
                                                                                adding = False;
                                                                            }}
                                                                        >Edit</button>
                                                                        <button
                                                                            type="button"
                                                                            class="danger"
                                                                            onClick={lambda { remove(x.id) }}
                                                                        >Delete</button>
                                                                    </div>
                                                                </div>
                                                        )}
                                                    </li>
                                                    for x in trip.expenses
                                                ]}
                                            </ul>
                                    )}
                                </div>
                            </div>
                            <div class="stack">
                                <div class="card">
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
                                                    <th scope="row">
                                                        {m.email + (" (you)" if m.me else "")}
                                                    </th>
                                                    <td class="amount">{fmt_cents(m.paid)}</td>
                                                    <td class="amount">{fmt_cents(m.share)}</td>
                                                    <td
                                                        class={"amount " + ("owe" if m.balance < 0 else "get" if m.balance > 0 else "muted")}
                                                    >{fmt_cents(m.balance)}</td>
                                                </tr>
                                                for m in trip.members
                                            ]}
                                        </tbody>
                                    </table>
                                    <p
                                        class="muted small"
                                    >A payment counts as paid by who sent it and owed by who got it.</p>
                                </div>
                                <div class="card">
                                    <h2>Settle up</h2>
                                    {(
                                        <p class="muted">Everyone is settled up.</p>
                                            if len(trip.settle) == 0
                                            else <ul class="list">
                                                {[
                                                    <li class="spread">
                                                        <span>
                                                            {f"{t.from_email} pays {t.to_email} "}
                                                            <strong class="amount">
                                                                {fmt_cents(t.cents)}
                                                            </strong>
                                                        </span>
                                                        <button
                                                            type="button"
                                                            class="small"
                                                            onClick={lambda { settle_one(t) }}
                                                        >Record</button>
                                                    </li>
                                                    for t in trip.settle
                                                ]}
                                            </ul>
                                    )}
                                </div>
                                <form class="card stack" onSubmit={pay}>
                                    <h2>Record a payment</h2>
                                    <label for="pay-from">From</label>
                                    <select
                                        id="pay-from"
                                        value={pay_from if pay_from != "" else trip.me}
                                        onChange={lambda (e: any) { pay_from = e.target.value; }}
                                    >
                                        {[
                                            <option value={m.id}>
                                                {m.email + (" (you)" if m.me else "")}
                                            </option>
                                            for m in trip.members
                                        ]}
                                    </select>
                                    <label for="pay-to">To</label>
                                    <select
                                        id="pay-to"
                                        value={pay_to if pay_to != "" else ([m.id for m in trip.members if m.id != trip.me] + [trip.me])[0]}
                                        onChange={lambda (e: any) { pay_to = e.target.value; }}
                                    >
                                        {[
                                            <option value={m.id}>
                                                {m.email + (" (you)" if m.me else "")}
                                            </option>
                                            for m in trip.members
                                        ]}
                                    </select>
                                    <label for="pay-amount">Amount</label>
                                    <input
                                        id="pay-amount"
                                        inputmode="decimal"
                                        placeholder="0.00"
                                        value={pay_amount}
                                        onInput={lambda (e: any) { pay_amount = e.target.value; }}
                                    />
                                    <p class="error" role="alert">{pay_said}</p>
                                    <button
                                        type="submit"
                                        class="primary"
                                        disabled={busy}
                                    >Record payment</button>
                                </form>
                                <div class="card">
                                    <h2>Payments</h2>
                                    {(
                                        <p class="muted">No payments yet.</p>
                                            if len(trip.payments) == 0
                                            else <ul class="list">
                                                {[
                                                    <li>
                                                        <div class="spread">
                                                            <span>
                                                                {f"{p.from_email} paid {p.to_email}"}
                                                            </span>
                                                            <span class="amount">
                                                                {fmt_cents(p.cents)}
                                                            </span>
                                                        </div>
                                                        <div class="spread">
                                                            <span class="expense-meta">
                                                                {new(
                                                                    Date, p.made * 1000
                                                                ).toLocaleDateString()}
                                                            </span>
                                                            <button
                                                                type="button"
                                                                class="small danger"
                                                                onClick={lambda { unpay(p.id) }}
                                                            >Delete</button>
                                                        </div>
                                                    </li>
                                                    for p in trip.payments
                                                ]}
                                            </ul>
                                    )}
                                </div>
                                <div class="card stack">
                                    <h2>Invite friends</h2>
                                    <p
                                        class="muted small"
                                    >Anyone signed in to Tripsplit who enters this code joins the trip.</p>
                                    <p><span class="code">{trip.code}</span></p>
                                </div>
                                <button
                                    type="button"
                                    class="danger"
                                    onClick={leave}
                                >Leave trip</button>
                            </div>
                        </div>
                    </div>
        )}
    </section>;
}
