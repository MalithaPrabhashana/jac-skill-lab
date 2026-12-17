impl parse_amount(text: str) -> int {
    parts = text.strip().split(".");
    if len(parts) > 2 {
        raise ValueError("an amount is a number with at most two decimals, such as 12.50");
    }
    whole = parts[0];
    frac = parts[1] if len(parts) == 2 else "";
    if whole == "" or not whole.isdigit() or len(frac) > 2 or (frac != "" and not frac.isdigit()) {
        raise ValueError("an amount is a number with at most two decimals, such as 12.50");
    }
    cents = int(whole) * 100 + int((frac + "00")[:2]);
    if cents <= 0 {
        raise ValueError("an amount is more than zero");
    }
    return cents;
}

impl format_cents(cents: int) -> str {
    sign = "-" if cents < 0 else "";
    size = abs(cents);
    return f"{sign}{size // 100}.{size % 100:02d}";
}

impl split_equal(total: int, people: int) -> list[int] {
    base = total // people;
    extra = total - base * people;
    return [base + 1 if i < extra else base for i in range(people)];
}

impl shares_for(total: int, sharers: list[str], exact: dict[str, int]) -> dict[str, int] {
    if len(exact) == 0 {
        if len(sharers) == 0 {
            raise ValueError("choose who shares the expense");
        }
        names = sorted(sharers);
        if total < len(names) {
            raise ValueError("the amount is too small to give each person a cent");
        }
        parts = split_equal(total, len(names));
        return {names[i]: parts[i] for i in range(len(names))};
    }
    if min(exact.values()) <= 0 {
        raise ValueError("each share is more than zero");
    }
    if sum(exact.values()) != total {
        raise ValueError(
            f"the shares add to {format_cents(sum(exact.values()))} but the amount is "
            f"{format_cents(total)}",
        );
    }
    return dict(exact);
}

impl zero_groups(bal: list[int]) -> list[list[int]] {
    k = len(bal);
    full = (1 << k) - 1;
    total = [0] * (full + 1);
    best = [0] * (full + 1);
    pick = [0] * (full + 1);
    for mask in range(1, full + 1) {
        for i in range(k) {
            if (mask >> i) & 1 == 1 {
                total[mask] = total[mask ^ (1 << i)] + bal[i];
                break;
            }
        }
    }
    for mask in range(1, full + 1) {
        bestv = -1;
        choice = 0;
        for i in range(k) {
            if (mask >> i) & 1 == 1 and best[mask ^ (1 << i)] > bestv {
                bestv = best[mask ^ (1 << i)];
                choice = i;
            }
        }
        best[mask] = bestv + (1 if total[mask] == 0 else 0);
        pick[mask] = choice;
    }
    order: list[int] = [];
    mask = full;
    while mask != 0 {
        order.append(pick[mask]);
        mask = mask ^ (1 << pick[mask]);
    }
    order.reverse();
    groups: list[list[int]] = [];
    current: list[int] = [];
    running = 0;
    for i in order {
        current.append(i);
        running += bal[i];
        if running == 0 {
            groups.append(current);
            current = [];
        }
    }
    return groups;
}

impl settle(balances: dict[str, int]) -> list[tuple[str, str, int]] {
    names = sorted([n for n in balances.keys() if balances[n] != 0]);
    bal = [balances[n] for n in names];
    groups: list[list[int]] = [list(range(len(names)))];
    if len(names) <= 16 and len(names) > 0 {
        groups = zero_groups(bal);
    }
    plan: list[tuple[str, str, int]] = [];
    for g in groups {
        owed = [[names[i], -bal[i]] for i in g if bal[i] < 0];
        due = [[names[i], bal[i]] for i in g if bal[i] > 0];
        di = 0;
        ci = 0;
        while di < len(owed) and ci < len(due) {
            cents = min(owed[di][1], due[ci][1]);
            plan.append((owed[di][0], due[ci][0], cents));
            owed[di][1] -= cents;
            due[ci][1] -= cents;
            if owed[di][1] == 0 {
                di += 1;
            }
            if due[ci][1] == 0 {
                ci += 1;
            }
        }
    }
    return plan;
}
