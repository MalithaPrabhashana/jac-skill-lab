impl parse_cents(text: str) -> int {
    t = text.strip();
    (whole, sep, frac) = t.partition(".");
    if not (whole.isascii() and whole.isdigit())
        or len(frac) > 2
        or (frac != "" and not (frac.isascii() and frac.isdigit()))
    {
        raise ValueError("an amount is a number with at most two decimals, such as 12.50");
    }
    return int(whole) * 100 + int((frac + "00")[:2]);
}

impl cents_text(c: int) -> str {
    sign = "-" if c < 0 else "";
    a = abs(c);
    return f"{sign}{a // 100}.{a % 100:02d}";
}

impl split_equal(total: int, users: list[str]) -> dict[str, int] {
    ordered = sorted(users);
    n = len(ordered);
    base = total // n;
    extra = total - base * n;
    shares: dict[str, int] = {};
    for i in range(n) {
        shares[ordered[i]] = base + (1 if i < extra else 0);
    }
    return shares;
}

impl exact_problem(total: int, shares: dict[str, int]) -> str {
    if len(shares) == 0 {
        return "Choose who shares the expense.";
    }
    s = sum(shares.values());
    if s != total {
        return f"The exact shares add up to {cents_text(s)}, not {cents_text(total)}.";
    }
    return "";
}

impl balances(users: list[str], entries: list[Entry]) -> dict[str, int] {
    bal: dict[str, int] = {};
    for u in users {
        bal[u] = 0;
    }
    for e in entries {
        bal[e.payer] = bal.get(e.payer, 0) + e.amount;
        for (who, c) in e.shares.items() {
            bal[who] = bal.get(who, 0) - c;
        }
    }
    return bal;
}

impl pair_up(names: list[str], vals: list[int]) -> list[Transfer] {
    creditors = [i for i in range(len(names)) if vals[i] > 0];
    debtors = [i for i in range(len(names)) if vals[i] < 0];
    left: dict[int, int] = {};
    for i in range(len(names)) {
        left[i] = vals[i];
    }
    out: list[Transfer] = [];
    ci = 0;
    di = 0;
    while ci < len(creditors) and di < len(debtors) {
        c = creditors[ci];
        d = debtors[di];
        amount = min(left[c], -left[d]);
        out.append(Transfer(payer=names[d], payee=names[c], cents=amount));
        left[c] = left[c] - amount;
        left[d] = left[d] + amount;
        if left[c] == 0 {
            ci += 1;
        }
        if left[d] == 0 {
            di += 1;
        }
    }
    return out;
}

impl best_groups(vals: list[int]) -> list[list[int]] {
    n = len(vals);
    full = (1 << n) - 1;
    sums: list[int] = [0] * (full + 1);
    best: list[int] = [0] * (full + 1);
    pick: list[int] = [0] * (full + 1);
    for m in range(1, full + 1) {
        low = 0;
        while ((m >> low) & 1) == 0 {
            low += 1;
        }
        sums[m] = sums[m & (m - 1)] + vals[low];
        top = -1;
        choice = 0;
        for i in range(n) {
            if ((m >> i) & 1) == 1 and best[m ^ (1 << i)] > top {
                top = best[m ^ (1 << i)];
                choice = i;
            }
        }
        best[m] = top + (1 if sums[m] == 0 else 0);
        pick[m] = choice;
    }
    groups: list[list[int]] = [];
    group: list[int] = [];
    m = full;
    while m > 0 {
        i = pick[m];
        group.append(i);
        m = m ^ (1 << i);
        if sums[m] == 0 {
            groups.append(group);
            group = [];
        }
    }
    return groups;
}

impl settle(bal: dict[str, int]) -> list[Transfer] {
    names = sorted([u for u in bal.keys() if bal[u] != 0]);
    vals = [bal[u] for u in names];
    n = len(names);
    if n == 0 {
        return [];
    }
    if n > 12 {
        return pair_up(names, vals);
    }
    out: list[Transfer] = [];
    for g in best_groups(vals) {
        out = out + pair_up([names[i] for i in g], [vals[i] for i in g]);
    }
    return out;
}
