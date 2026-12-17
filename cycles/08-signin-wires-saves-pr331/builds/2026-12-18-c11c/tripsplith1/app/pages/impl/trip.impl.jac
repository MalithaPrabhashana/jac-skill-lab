impl page(id: str) -> JsxPage {
    has name: str = "";
    has currency: str = "";
    has code: str = "";
    has members: list[str] = [];
    has loaded: bool = False;
    has error: str = "";
    has expenses: list[ExpenseView] = [];
    has lines: list[AccountLine] = [];
    has steps: list[SettleLine] = [];
    has editing: str = "";
    has title: str = "";
    has amount: str = "";
    has payer: str = "";
    has split: str = "equal";
    has picked: dict[str, bool] = {};
    has exacts: dict[str, str] = {};
    has from_who: str = "";
    has to_who: str = "";
    has paid_text: str = "";

    def reset_form {
        editing = "";
        title = "";
        amount = "";
        split = "equal";
        exacts = {m: "" for m in members};
        picked = {m: True for m in members};
        payer = members[0] if members else "";
    }

    def reset_payment {
        from_who = members[0] if members else "";
        to_who = members[1] if len(members) > 1 else from_who;
        paid_text = "";
    }

    def start_edit(x: ExpenseView) {
        editing = x.id;
        title = x.title;
        amount = x.amount;
        payer = x.payer;
        split = x.split;
        picked = {m: len([s for s in x.shares if s.user == m]) > 0 for m in members};
        exacts = {m: ([s.amount for s in x.shares if s.user == m] + [""])[0] for m in members};
    }

    async def reload {
        try {
            expenses = await trip_expenses(id);
            statement = await trip_accounts(id);
            lines = statement.lines;
            steps = statement.settle;
        } except RemoteError as e {
            error = e.detail;
        }
    }

    async can with entry {
        try {
            v = await trip_detail(id);
            name = v.name;
            currency = v.currency;
            code = v.code;
            members = v.members;
            reset_form();
            reset_payment();
            await reload();
        } except RemoteError as e {
            error = e.detail;
        }
        loaded = True;
    }

    async def save(e: any) {
        e.preventDefault();
        error = "";
        chosen = [
            ShareLine(user=m, included=picked.get(m, False), amount=exacts.get(m, ""))
            for m in members
        ];
        try {
            if editing == "" {
                await add_expense(id, title, amount, payer, split, chosen);
            } else {
                await edit_expense(editing, title, amount, payer, split, chosen);
            }
            reset_form();
            await reload();
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async def drop(eid: str) {
        error = "";
        try {
            await delete_expense(eid);
            if editing == eid {
                reset_form();
            }
            await reload();
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async def record(e: any) {
        e.preventDefault();
        error = "";
        try {
            await pay(id, from_who, to_who, paid_text);
            paid_text = "";
            await reload();
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async def pay_now(payer_name: str, payee_name: str, text: str) {
        error = "";
        try {
            await pay(id, payer_name, payee_name, text);
            await reload();
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async def quit {
        error = "";
        try {
            await leave_trip(id);
            navigate("/");
        } except RemoteError as e {
            error = e.detail;
        }
    }

    return <main>
        <p><Link to="/">All trips</Link></p>
        {<p>Loading...</p> if not loaded else None}
        {<h2>{name} ({currency})</h2> if loaded and name != "" else None}
        {<p>Invite code: <strong>{code}</strong></p> if name != "" else None}
        <h3>Members</h3>
        <ul>{[<li>{m}</li> for m in members]}</ul>
        <h3>Balances</h3>
        <p
        >Paid and owed include payments. A plus balance is owed to the member; a minus balance is what they owe.</p>
        <table>
            <thead><tr><th>Member</th><th>Paid</th><th>Owed</th><th>Balance</th></tr></thead>
            <tbody>
                {[
                    <tr><td>{a.user}</td><td>{a.paid}</td><td>{a.owed}</td><td>{a.balance}</td></tr>
                    for a in lines
                ]}
            </tbody>
        </table>
        <h3>Settle up</h3>
        {<p>Everyone is settled.</p> if loaded and len(steps) == 0 else None}
        <ul>
            {[
                <li>{s.payer} pays {s.payee} {s.amount} {currency}<button
                        onClick={lambda { pay_now(s.payer, s.payee, s.amount) }}
                    >Record</button></li>
                for s in steps
            ]}
        </ul>
        <form onSubmit={record}>
            <h3>Record a payment</h3>
            <label>From
                <select value={from_who} onChange={lambda (e: any) { from_who = e.target.value; }}>
                    {[<option value={m}>{m}</option> for m in members]}
                </select></label>
            <label>To
                <select value={to_who} onChange={lambda (e: any) { to_who = e.target.value; }}>
                    {[<option value={m}>{m}</option> for m in members]}
                </select></label>
            <label>Amount <input
                    value={paid_text}
                    inputMode="decimal"
                    onInput={lambda (e: any) { paid_text = e.target.value; }}
                /></label>
            <button type="submit">Record payment</button>
        </form>
        <h3>Expenses</h3>
        {<p>No expenses yet.</p> if loaded and len(expenses) == 0 else None}
        <ul>
            {[
                <li><strong>{x.title}</strong> {x.amount} {currency}, paid by {x.payer}{<em
                    >(payment)</em>
                        if x.kind == "payment"
                        else None}<div>
                        {", ".join([s.user + " " + s.amount for s in x.shares])}
                    </div>{<button onClick={lambda { start_edit(x); }}>Edit</button>
                        if x.kind == "expense"
                        else None}<button onClick={lambda { drop(x.id) }}>Delete</button></li>
                for x in expenses
            ]}
        </ul>
        <form onSubmit={save}>
            {<h3>Edit expense</h3> if editing != "" else <h3>Add an expense</h3>}
            <label>What it was for <input
                    value={title}
                    onInput={lambda (e: any) { title = e.target.value; }}
                /></label>
            <label>Amount <input
                    value={amount}
                    inputMode="decimal"
                    onInput={lambda (e: any) { amount = e.target.value; }}
                /></label>
            <label>Paid by
                <select value={payer} onChange={lambda (e: any) { payer = e.target.value; }}>
                    {[<option value={m}>{m}</option> for m in members]}
                </select></label>
            <label>Split
                <select value={split} onChange={lambda (e: any) { split = e.target.value; }}>
                    <option value="equal">Equal</option>
                    <option value="exact">Exact amounts</option>
                </select></label>
            <fieldset>
                <legend>Shared by</legend>
                {[
                    <div>
                        <label><input
                                type="checkbox"
                                checked={picked.get(m, False)}
                                onChange={lambda (e: any) { picked = {k: (e.target.checked if k == m else v) for (k, v) in picked.items()}; }}
                            /> {m}</label>
                        {<input
                            value={exacts.get(m, "")}
                            placeholder="amount"
                            onInput={lambda (e: any) { exacts = {k: (e.target.value if k == m else v) for (k, v) in exacts.items()}; }}
                        />
                            if split == "exact"
                            else None}
                    </div>
                    for m in members
                ]}
            </fieldset>
            <button type="submit">{"Save" if editing != "" else "Add expense"}</button>
            {<button type="button" onClick={reset_form}>Cancel</button> if editing != "" else None}
        </form>
        <h3>Leave</h3>
        {<button onClick={quit}>Leave trip</button> if name != "" else None}
        {<p role="alert">{error}</p> if error != "" else None}
    </main>;
}
