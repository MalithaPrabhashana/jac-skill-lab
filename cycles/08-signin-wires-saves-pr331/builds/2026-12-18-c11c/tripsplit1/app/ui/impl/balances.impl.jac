impl signed_text(cents: int) -> str {
    return ("+" if cents > 0 else "") + money_text(cents);
}

impl Balances(view: TripView, onChanged: Callable[[TripView], None]) -> JsxElement {
    has formOpen: bool = False;
    has sender: str = view.me;
    has receiver: str = "";
    has amount: str = "";
    has error: str = "";
    has listError: str = "";
    has busy: bool = False;

    names = {m.user: m.name + (" (you)" if m.user == view.me else "") for m in view.members};
    current = [m for m in view.members if m.current];

    def prefill(x: TransferView) {
        sender = x.sender;
        receiver = x.receiver;
        amount = money_text(x.cents);
        error = "";
        formOpen = True;
    }

    async def record(e: any) {
        e.preventDefault();
        error = "";
        busy = True;
        try {
            v = await record_payment(view.id, sender, receiver, amount);
            busy = False;
            formOpen = False;
            amount = "";
            receiver = "";
            onChanged(v);
        } except RemoteError as err {
            busy = False;
            error = err.detail;
        }
    }

    async def drop(y: PaymentView) {
        listError = "";
        if not window.confirm(f"Delete the payment of {money_text(y.amount)}?") {
            return;
        }
        try {
            onChanged(await remove_payment(view.id, y.id));
        } except RemoteError as err {
            listError = err.detail;
        }
    }

    return <section class="card stack">
        <h2>Balances</h2>
        <table class="balances">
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
                        <td>{names[m.user]}{"" if m.current else " (left)"}</td>
                        <td class="num">{money_text(m.paid)}</td>
                        <td class="num">{money_text(m.owes)}</td>
                        <td
                            class={"num " + ("pos" if m.balance > 0 else ("negv" if m.balance < 0 else ""))}
                        >{signed_text(m.balance)}</td>
                    </tr>
                    for m in view.members
                ]}
            </tbody>
        </table>
        <h3>Settle up</h3>
        {<p class="empty">Everyone is settled up.</p>
            if len(view.transfers) == 0
            else <ul class="list">
                {[
                    <li class="transfer">
                        <span><b>{names.get(x.sender, "?")}</b> pays <b>
                                {names.get(x.receiver, "?")}
                            </b> <span class="num">{money_text(x.cents)}</span></span>
                        <button class="link" onClick={lambda { prefill(x); }}>Record</button>
                    </li>
                    for x in view.transfers
                ]}
            </ul>}
        {<button
            onClick={lambda {
                formOpen = True;
                error = "";
            }}
        >Record a payment</button>
            if not formOpen
            else <form class="card stack editor" onSubmit={record}>
                <h3>Record a payment</h3>
                <div class="grid two tight">
                    <label class="field">
                        <span>From</span>
                        <select
                            value={sender}
                            onChange={lambda (e: any) { sender = e.target.value; }}
                        >
                            {[<option value={m.user}>{names[m.user]}</option> for m in current]}
                        </select>
                    </label>
                    <label class="field">
                        <span>To</span>
                        <select
                            value={receiver}
                            onChange={lambda (e: any) { receiver = e.target.value; }}
                        >
                            <option value="">Choose…</option>
                            {[<option value={m.user}>{names[m.user]}</option> for m in current]}
                        </select>
                    </label>
                </div>
                <label class="field">
                    <span>Amount ({view.currency})</span>
                    <input
                        type="text"
                        inputmode="decimal"
                        required
                        placeholder="0.00"
                        value={amount}
                        onInput={lambda (e: any) { amount = e.target.value; }}
                    />
                </label>
                <p class="error" role="alert">{error}</p>
                <div class="row">
                    <button type="submit" class="primary" disabled={busy}>Record payment</button>
                    <button type="button" onClick={lambda { formOpen = False; }}>Cancel</button>
                </div>
            </form>}
        {None
            if len(view.payments) == 0
            else <div class="stack">
                <h3>Payments</h3>
                <ul class="list">
                    {[
                        <li class="transfer">
                            <span class="stack" style="gap:0">
                                <span><b>{names.get(y.sender, "?")}</b> paid <b>
                                        {names.get(y.receiver, "?")}
                                    </b> <span class="num">{money_text(y.amount)}</span></span>
                                <span class="muted small">{y.when}</span>
                            </span>
                            <button class="link danger" onClick={lambda { drop(y) }}>Delete</button>
                        </li>
                        for y in view.payments
                    ]}
                </ul>
            </div>}
        <p class="error" role="alert">{listError}</p>
    </section>;
}
