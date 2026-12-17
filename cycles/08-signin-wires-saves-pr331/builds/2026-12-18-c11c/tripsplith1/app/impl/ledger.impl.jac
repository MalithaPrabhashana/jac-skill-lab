impl parse_cents(text: str) -> int {
    parts = text.strip().split(".");
    whole = parts[0];
    frac = parts[1] if len(parts) == 2 else "";
    if len(parts) > 2
        or not whole.isdigit()
        or (len(parts) == 2 and (not frac.isdigit() or len(frac) > 2))
    {
        raise ValueError(f"'{text}' is not an amount of money, such as 12.50");
    }
    cents = int(frac.ljust(2, "0")) if frac != "" else 0;
    return int(whole) * 100 + cents;
}

impl show_cents(cents: int) -> str {
    sign = "-" if cents < 0 else "";
    c = abs(cents);
    return f"{sign}{c // 100}.{c % 100:02d}";
}

impl split_equal(total: int, people: list[str]) -> dict[str, int] {
    if len(people) == 0 {
        raise ValueError("choose at least one member to share it");
    }
    names = sorted(people);
    base = total // len(names);
    extra = total - base * len(names);
    shares: dict[str, int] = {};
    for (i, name) in enumerate(names) {
        shares[name] = base + (1 if i < extra else 0);
    }
    return shares;
}

impl plan_shares(
    total: int, split: str, payer: str, members: list[str], lines: list[ShareLine]
) -> dict[str, int] {
    if total <= 0 {
        raise ValueError("an amount must be more than zero");
    }
    if payer not in members {
        raise ValueError("who paid must be a member of the trip");
    }
    sharing = [l for l in lines if l.included];
    if not sharing {
        raise ValueError("choose at least one member to share it");
    }
    for l in sharing {
        if l.user not in members {
            raise ValueError(f"{l.user} is not a member of the trip");
        }
    }
    if split == "equal" {
        return split_equal(total, [l.user for l in sharing]);
    }
    if split != "exact" {
        raise ValueError("a split is equal or exact");
    }
    shares: dict[str, int] = {};
    for l in sharing {
        amount = parse_cents(l.amount);
        if amount <= 0 {
            raise ValueError(f"{l.user}'s share must be more than zero, or leave them out");
        }
        shares[l.user] = amount;
    }
    added = sum(shares.values());
    if added != total {
        raise ValueError(f"the shares add up to {show_cents(added)}, not {show_cents(total)}");
    }
    return shares;
}

impl charges_of(trip: Trip) -> list[Charge] {
    out: list[Charge] = [];
    for e in [trip ->:Holds:-> [?:Expense]] {
        out.append(Charge(payer=e.payer, cents=e.cents, shares=e.shares));
    }
    return out;
}

impl accounts(charges: list[Charge], members: list[str]) -> list[Account] {
    paid: dict[str, int] = {};
    owed: dict[str, int] = {};
    for m in members {
        paid[m] = 0;
        owed[m] = 0;
    }
    for c in charges {
        paid[c.payer] = paid.get(c.payer, 0) + c.cents;
        for (who, cents) in c.shares.items() {
            owed[who] = owed.get(who, 0) + cents;
        }
    }
    return [
        Account(user=m, paid=paid[m], owed=owed[m], balance=paid[m] - owed[m])
        for m in sorted(members)
    ];
}

impl balances(charges: list[Charge], members: list[str]) -> dict[str, int] {
    bal: dict[str, int] = {};
    for a in accounts(charges, members) {
        bal[a.user] = a.balance;
    }
    return bal;
}

impl settle_group(names: list[str], vals: list[int], group: list[int]) -> list[Suggestion] {
    cred_who: list[str] = [];
    cred_amt: list[int] = [];
    debt_who: list[str] = [];
    debt_amt: list[int] = [];
    for i in group {
        if vals[i] > 0 {
            cred_who.append(names[i]);
            cred_amt.append(vals[i]);
        } else {
            debt_who.append(names[i]);
            debt_amt.append(-vals[i]);
        }
    }
    out: list[Suggestion] = [];
    a = 0;
    b = 0;
    while a < len(cred_amt) and b < len(debt_amt) {
        pay = min(cred_amt[a], debt_amt[b]);
        out.append(Suggestion(payer=debt_who[b], payee=cred_who[a], cents=pay));
        cred_amt[a] -= pay;
        debt_amt[b] -= pay;
        if cred_amt[a] == 0 {
            a += 1;
        }
        if debt_amt[b] == 0 {
            b += 1;
        }
    }
    return out;
}

impl settle(bal: dict[str, int]) -> list[Suggestion] {
    names = sorted([n for n in bal.keys() if bal[n] != 0]);
    k = len(names);
    if k == 0 {
        return [];
    }
    vals = [bal[n] for n in names];
    if k > MOST_PEOPLE_FOR_FEWEST {
        return settle_group(names, vals, list(range(k)));
    }
    size = 1 << k;
    sums: list[int] = [0] * size;
    best: list[int] = [0] * size;
    for mask in range(1, size) {
        low = mask & (-mask);
        sums[mask] = sums[mask ^ low] + vals[low.bit_length() - 1];
        top = 0;
        for j in range(k) {
            if ((mask >> j) & 1) == 1 and best[mask ^ (1 << j)] > top {
                top = best[mask ^ (1 << j)];
            }
        }
        best[mask] = top + (1 if sums[mask] == 0 else 0);
    }
    marks: list[int] = [];
    mask = size - 1;
    while mask != 0 {
        if sums[mask] == 0 {
            marks.append(mask);
        }
        target = best[mask] - (1 if sums[mask] == 0 else 0);
        nxt = -1;
        for j in range(k) {
            if nxt == -1 and ((mask >> j) & 1) == 1 and best[mask ^ (1 << j)] == target {
                nxt = mask ^ (1 << j);
            }
        }
        mask = nxt;
    }
    out: list[Suggestion] = [];
    done = 0;
    for m in reversed(marks) {
        block = m ^ done;
        done = m;
        out.extend(settle_group(names, vals, [i for i in range(k) if ((block >> i) & 1) == 1]));
    }
    return out;
}
