impl parse_cents(text: str) -> int {
    t = text.strip().replace(",", ".");
    if t.startswith("+") {
        t = t[1:];
    }
    if t == "" or t.count(".") > 1 {
        raise ValueError("Enter an amount such as 12.50.");
    }
    (whole, dot, frac) = t.partition(".");
    if whole == "" {
        whole = "0";
    }
    plain = whole.isascii() and frac.isascii();
    if not plain
        or not whole.isdigit()
        or (frac != "" and not frac.isdigit())
        or (dot != "" and frac == "")
    {
        raise ValueError("Enter an amount such as 12.50.");
    }
    if len(frac) > 2 {
        raise ValueError("An amount has at most two digits after the point.");
    }
    if len(whole) > 10 {
        raise ValueError("That amount is too large.");
    }
    return int(whole) * 100 + int((frac + "00")[:2]);
}

impl show_cents(cents: int) -> str {
    sign = "-" if cents < 0 else "";
    a = abs(cents);
    return f"{sign}{a // 100}.{a % 100:02d}";
}

impl equal_split(total: int, count: int) -> list[int] {
    if count <= 0 {
        return [];
    }
    base = total // count;
    extra = total - base * count;
    return [base + (1 if i < extra else 0) for i in range(count)];
}

impl settle(balances: dict[str, int]) -> list[Move] {
    keys = sorted([k for k in balances if balances[k] != 0]);
    amounts = [balances[k] for k in keys];
    if sum(amounts) != 0 {
        raise ValueError("balances do not add up to zero");
    }
    if not keys {
        return [];
    }
    order = zero_sum_order(keys, amounts);
    moves: list[Move] = [];
    group: list[tuple[str, int]] = [];
    running = 0;
    for i in order {
        group.append((keys[i], amounts[i]));
        running += amounts[i];
        if running == 0 {
            moves.extend(settle_group(group));
            group = [];
        }
    }
    return moves;
}

impl zero_sum_order(keys: list[str], amounts: list[int]) -> list[int] {
    n = len(keys);
    if n > 14 {
        return list(range(n));
    }
    full = (1 << n) - 1;
    total = [0] * (full + 1);
    best = [0] * (full + 1);
    for mask in range(1, full + 1) {
        low = mask & -mask;
        bit = low.bit_length() - 1;
        total[mask] = total[mask ^ low] + amounts[bit];
        top = 0;
        for i in range(n) {
            if mask & (1 << i) {
                top = max(top, best[mask ^ (1 << i)]);
            }
        }
        best[mask] = top + (1 if total[mask] == 0 else 0);
    }
    order: list[int] = [];
    mask = full;
    while mask {
        gain = 1 if total[mask] == 0 else 0;
        for i in range(n) {
            if mask & (1 << i) and best[mask ^ (1 << i)] + gain == best[mask] {
                order.insert(0, i);
                mask = mask ^ (1 << i);
                break;
            }
        }
    }
    return order;
}

impl settle_group(group: list[tuple[str, int]]) -> list[Move] {
    debtors = [Side(key=k, left=-c) for (k, c) in group if c < 0];
    creditors = [Side(key=k, left=c) for (k, c) in group if c > 0];
    moves: list[Move] = [];
    while debtors and creditors {
        debtors.sort(key=lambda (s: Side) -> tuple[int, str] { (-s.left, s.key) });
        creditors.sort(key=lambda (s: Side) -> tuple[int, str] { (-s.left, s.key) });
        d = debtors[0];
        c = creditors[0];
        pay = min(d.left, c.left);
        moves.append(Move(payer=d.key, payee=c.key, cents=pay));
        d.left -= pay;
        c.left -= pay;
        if d.left == 0 {
            debtors.pop(0);
        }
        if c.left == 0 {
            creditors.pop(0);
        }
    }
    return moves;
}
