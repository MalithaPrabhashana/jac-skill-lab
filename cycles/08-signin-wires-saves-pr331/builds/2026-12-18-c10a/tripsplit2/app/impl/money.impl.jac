impl parse_cents(text: str) -> int | None {
    s = text.strip().replace(",", ".");
    parts = s.split(".");
    if len(parts) > 2 {
        return None;
    }
    whole = parts[0];
    frac = parts[1] if len(parts) == 2 else "";
    if whole == "" and frac == "" {
        return None;
    }
    if len(frac) > 2 or len(whole) > 10 {
        return None;
    }
    if [c for c in whole + frac if c not in DIGITS] {
        return None;
    }
    cents = int(whole if whole != "" else "0") * 100 + int((frac + "00")[:2]);
    return cents if cents <= MOST_CENTS else None;
}

impl show_cents(cents: int) -> str {
    sign = "-" if cents < 0 else "";
    size = abs(cents);
    rest = size % 100;
    return sign + str((size - rest) // 100) + "." + ("0" if rest < 10 else "") + str(rest);
}

impl split_equal(total: int, count: int) -> list[int] {
    if count <= 0 {
        raise ValueError("a share needs at least one member");
    }
    base = total // count;
    extra = total - base * count;
    return [base + (1 if i < extra else 0) for i in range(count)];
}

impl settle(balances: list[int]) -> list[Debt] {
    if sum(balances) != 0 {
        raise ValueError(f"balances add up to {sum(balances)}, not 0");
    }
    owing = [i for i in range(len(balances)) if balances[i] != 0];
    groups = zero_groups(balances, owing) if len(owing) <= EXACT_SEARCH else [owing];
    debts: list[Debt] = [];
    for g in groups {
        debts.extend(settle_group(balances, g));
    }
    return debts;
}

impl zero_groups(balances: list[int], owing: list[int]) -> list[list[int]] {
    n = len(owing);
    full = (1 << n) - 1;
    sums = [0] * (full + 1);
    best = [0] * (full + 1);
    for mask in range(1, full + 1) {
        low = 0;
        while not (mask >> low) & 1 {
            low += 1;
        }
        sums[mask] = sums[mask & (mask - 1)] + balances[owing[low]];
        most = 0;
        for i in range(n) {
            if (mask >> i) & 1 and best[mask ^ (1 << i)] > most {
                most = best[mask ^ (1 << i)];
            }
        }
        best[mask] = most + (1 if sums[mask] == 0 else 0);
    }
    groups: list[list[int]] = [];
    current: list[int] = [];
    mask = full;
    while mask != 0 {
        want = best[mask] - (1 if sums[mask] == 0 else 0);
        i = 0;
        while not ((mask >> i) & 1 and best[mask ^ (1 << i)] == want) {
            i += 1;
        }
        current.append(owing[i]);
        mask = mask ^ (1 << i);
        if sums[mask] == 0 {
            groups.append(sorted(current));
            current = [];
        }
    }
    return groups;
}

impl settle_group(balances: list[int], group: list[int]) -> list[Debt] {
    left = {i: balances[i] for i in group};
    debts: list[Debt] = [];
    while True {
        creditors = sorted(
            [i for i in group if left[i] > 0],
            key=lambda (i: int) -> tuple[int, int] { (-left[i], i) },
        );
        debtors = sorted(
            [i for i in group if left[i] < 0],
            key=lambda (i: int) -> tuple[int, int] { (left[i], i) },
        );
        if not creditors or not debtors {
            return debts;
        }
        (c, d) = (creditors[0], debtors[0]);
        amount = min(left[c], -left[d]);
        debts.append(Debt(debtor=d, creditor=c, cents=amount));
        left[c] -= amount;
        left[d] += amount;
    }
}

impl cents_in(text: str) -> int {
    cents = parse_cents(text);
    return cents if cents is not None else 0;
}
