impl parse_cents(text: str) -> int {
    s = text.strip();
    (whole, dot, frac) = s.partition(".");
    ok = whole.isdigit() and len(frac) <= 2 and (frac == "" or frac.isdigit());
    if not ok {
        raise ValueError(f"'{text}' is not an amount of money: write it as 12 or 12.50.");
    }
    return int(whole) * 100 + int((frac + "00")[:2]);
}

impl format_cents(cents: int) -> str {
    sign = "-" if cents < 0 else "";
    c = abs(cents);
    return f"{sign}{c // 100}.{c % 100:02d}";
}

impl split_equal(total: int, count: int) -> list[int] {
    if count < 1 {
        raise ValueError("There is nobody to share it.");
    }
    base = total // count;
    extra = total - base * count;
    return [base + (1 if i < extra else 0) for i in range(count)];
}

impl plan_shares(
    total: int, mode: str, among: list[str], exact: dict[str, str], members: list[str]
) -> list[Share] {
    if total <= 0 {
        raise ValueError("The amount must be more than zero.");
    }
    if mode == "equal" {
        names = sorted(set(among));
        if len(names) == 0 {
            raise ValueError("Choose who shares this expense.");
        }
        for who in names {
            if who not in members {
                raise ValueError(f"{who} is not a member of this trip.");
            }
        }
        parts = split_equal(total, len(names));
        return [Share(user=names[i], cents=parts[i]) for i in range(len(names))];
    }
    if mode != "exact" {
        raise ValueError("Split it equally, or give exact amounts.");
    }
    shares: list[Share] = [];
    for who in sorted(exact.keys()) {
        text = exact[who].strip();
        if text != "" {
            if who not in members {
                raise ValueError(f"{who} is not a member of this trip.");
            }
            cents = parse_cents(text);
            if cents <= 0 {
                raise ValueError(
                    f"{who}'s share must be more than zero. Leave the box empty to leave them out."
                );
            }
            shares.append(Share(user=who, cents=cents));
        }
    }
    if len(shares) == 0 {
        raise ValueError("Give at least one person an amount.");
    }
    added = sum([s.cents for s in shares]);
    if added != total {
        raise ValueError(
            f"The shares add to {format_cents(added)}, but the amount is {format_cents(total)}."
        );
    }
    return shares;
}

impl books(members: list[str], lines: list[Line]) -> list[Row] {
    rows: list[Row] = [Row(user=m) for m in members];
    for line in lines {
        if line.payment {
            rows[members.index(line.payer)].sent += line.cents;
            rows[members.index(line.users[0])].got += line.cents;
        } else {
            rows[members.index(line.payer)].paid += line.cents;
            for k in range(len(line.users)) {
                rows[members.index(line.users[k])].owes += line.amounts[k];
            }
        }
    }
    for row in rows {
        row.balance = row.paid + row.sent - row.owes - row.got;
    }
    return rows;
}

impl fewest_payments(users: list[str], balances: list[int]) -> list[Transfer] {
    if len(users) != len(balances) {
        raise ValueError("Each member needs a balance.");
    }
    if sum(balances) != 0 {
        raise ValueError("The balances do not add up to zero.");
    }
    names: list[str] = [];
    amounts: list[int] = [];
    for i in range(len(users)) {
        if balances[i] != 0 {
            names.append(users[i]);
            amounts.append(balances[i]);
        }
    }
    n = len(amounts);
    if n > 14 {
        raise ValueError("Too many people are still owed or owing to settle exactly: at most 14.");
    }
    size = 1 << n;
    total = [0] * size;
    best = [0] * size;
    pick = [0] * size;
    for mask in range(1, size) {
        top = 0;
        for i in range(n) {
            if ((mask >> i) & 1) == 1 {
                top = i;
            }
        }
        total[mask] = total[mask ^ (1 << top)] + amounts[top];
        best_here = -1;
        choice_here = 0;
        for i in range(n) {
            if ((mask >> i) & 1) == 1 {
                if best[mask ^ (1 << i)] > best_here {
                    best_here = best[mask ^ (1 << i)];
                    choice_here = i;
                }
            }
        }
        best[mask] = best_here + (1 if total[mask] == 0 else 0);
        pick[mask] = choice_here;
    }
    order: list[int] = [];
    mask = size - 1;
    while mask != 0 {
        i = pick[mask];
        order.append(i);
        mask = mask ^ (1 << i);
    }
    transfers: list[Transfer] = [];
    group: list[int] = [];
    running = 0;
    for i in order {
        group.append(i);
        running += amounts[i];
        if running == 0 {
            transfers.extend(settle_group(group, names, amounts));
            group = [];
        }
    }
    return transfers;
}

impl settle_group(group: list[int], names: list[str], amounts: list[int]) -> list[Transfer] {
    owe = [[i, -amounts[i]] for i in group if amounts[i] < 0];
    due = [[i, amounts[i]] for i in group if amounts[i] > 0];
    out: list[Transfer] = [];
    a = 0;
    b = 0;
    while a < len(owe) and b < len(due) {
        x = min(owe[a][1], due[b][1]);
        out.append(Transfer(payer=names[owe[a][0]], payee=names[due[b][0]], cents=x));
        owe[a][1] -= x;
        due[b][1] -= x;
        if owe[a][1] == 0 {
            a += 1;
        }
        if due[b][1] == 0 {
            b += 1;
        }
    }
    return out;
}
