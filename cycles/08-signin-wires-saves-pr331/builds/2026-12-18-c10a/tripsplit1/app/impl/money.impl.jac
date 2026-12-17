impl fmt_cents(cents: int) -> str {
    sign = "-" if cents < 0 else "";
    c = abs(cents);
    return f"{sign}{c // 100}.{c % 100:02d}";
}

impl parse_cents(text: str) -> int {
    t = text.strip().replace(",", "");
    if t == "" {
        raise ValueError("Enter an amount, such as 12.50.");
    }
    (whole, dot, frac) = t.partition(".");
    if whole == "" {
        whole = "0";
    }
    if not whole.isdigit() or (dot != "" and (not frac.isdigit() or len(frac) > 2)) {
        raise ValueError("Enter an amount with at most two decimals, such as 12.50.");
    }
    if len(whole) > 9 {
        raise ValueError("That amount is too large.");
    }
    return int(whole) * 100 + int((frac + "00")[:2]);
}

impl cents_or(text: str, fallback: int) -> int {
    try {
        return parse_cents(text);
    } except ValueError {
        return fallback;
    }
}

impl split_equal(total: int, ways: int) -> list[int] {
    if ways < 1 {
        raise ValueError("Pick at least one person to share it.");
    }
    base = total // ways;
    extra = total % ways;
    return [base + (1 if i < extra else 0) for i in range(ways)];
}

impl check_shares(total: int, parts: list[int]) {
    if not parts {
        raise ValueError("Pick at least one person to share it.");
    }
    for p in parts {
        if p <= 0 {
            raise ValueError("Each share is more than zero.");
        }
    }
    given = sum(parts);
    if given != total {
        gap = total - given;
        raise ValueError(
            f"The shares add up to {fmt_cents(given)}, not {fmt_cents(total)}: "
                + (
                    f"{fmt_cents(gap)} is left to share."
                        if gap > 0
                        else f"{fmt_cents(-gap)} too much."
                ),
        );
    }
}

impl zero_groups(amounts: list[int]) -> list[list[int]] {
    n = len(amounts);
    if n == 0 {
        return [];
    }
    if n > 15 {
        return [list(range(n))];
    }
    full = (1 << n) - 1;
    sums = [0] * (full + 1);
    best = [0] * (full + 1);
    for mask in range(1, full + 1) {
        low = mask & -mask;
        i = low.bit_length() - 1;
        sums[mask] = sums[mask ^ low] + amounts[i];
        most = 0;
        for j in range(n) {
            bit = 1 << j;
            if mask & bit and best[mask ^ bit] > most {
                most = best[mask ^ bit];
            }
        }
        best[mask] = most + (1 if sums[mask] == 0 else 0);
    }
    groups: list[list[int]] = [];
    current: list[int] = [];
    mask = full;
    while mask {
        closes = 1 if sums[mask] == 0 else 0;
        for j in range(n) {
            bit = 1 << j;
            if mask & bit and best[mask ^ bit] + closes == best[mask] {
                current.append(j);
                mask = mask ^ bit;
                break;
            }
        }
        if sums[mask] == 0 {
            groups.append(sorted(current));
            current = [];
        }
    }
    return groups;
}

impl settle_group(balances: list[int], group: list[int]) -> list[tuple[int, int, int]] {
    owed = sorted(
        [i for i in group if balances[i] > 0],
        key=lambda (i: int) -> tuple[int, int] { (-balances[i], i) },
    );
    owing = sorted(
        [i for i in group if balances[i] < 0],
        key=lambda (i: int) -> tuple[int, int] { (balances[i], i) },
    );
    left = {i: abs(balances[i]) for i in group};
    out: list[tuple[int, int, int]] = [];
    a = 0;
    b = 0;
    while a < len(owing) and b < len(owed) {
        payer = owing[a];
        payee = owed[b];
        amount = min(left[payer], left[payee]);
        out.append((payer, payee, amount));
        left[payer] -= amount;
        left[payee] -= amount;
        if left[payer] == 0 {
            a += 1;
        }
        if left[payee] == 0 {
            b += 1;
        }
    }
    return out;
}

impl settle(balances: list[int]) -> list[tuple[int, int, int]] {
    if sum(balances) != 0 {
        raise ValueError("The balances do not add up to zero.");
    }
    open = [i for (i, b) in enumerate(balances) if b != 0];
    out: list[tuple[int, int, int]] = [];
    for g in zero_groups([balances[i] for i in open]) {
        out.extend(settle_group(balances, [open[k] for k in g]));
    }
    return out;
}
