impl parse_cents(text: str) -> int {
    s = text.strip().replace(",", "");
    if s == "" {
        raise ValueError("Enter an amount.");
    }
    (whole, dot, frac) = s.partition(".");
    if whole == "" and frac == "" {
        raise ValueError(f"'{text.strip()}' is not an amount.");
    }
    if whole == "" {
        whole = "0";
    }
    if not whole.isdigit() or (dot != "" and frac != "" and not frac.isdigit()) {
        raise ValueError(f"'{text.strip()}' is not an amount.");
    }
    if len(frac) > 2 {
        raise ValueError("An amount has at most two digits after the point.");
    }
    if len(whole) > 12 {
        raise ValueError("That amount is too large.");
    }
    return int(whole) * 100 + int((frac + "00")[:2]);
}

impl fmt_cents(cents: int) -> str {
    sign = "-" if cents < 0 else "";
    a = abs(cents);
    return f"{sign}{a // 100}.{a % 100:02d}";
}

impl split_equal(total: int, count: int) -> list[int] {
    if count <= 0 {
        raise ValueError("An expense is shared by at least one member.");
    }
    base = total // count;
    extra = total - base * count;
    return [base + (1 if i < extra else 0) for i in range(count)];
}

impl settle(balances: dict[str, int]) -> list[Move] {
    people = sorted([p for (p, b) in balances.items() if b != 0]);
    moves: list[Move] = [];
    for group in zero_sum_groups(people, balances) {
        moves.extend(settle_group(group, balances));
    }
    return moves;
}

impl settle_group(people: list[str], balances: dict[str, int]) -> list[Move] {
    left = {p: balances[p] for p in people};
    moves: list[Move] = [];
    forever {
        owing = sorted([p for p in people if left[p] < 0], key=lambda (p: str) -> int { left[p] });
        owed = sorted([p for p in people if left[p] > 0], key=lambda (p: str) -> int { -left[p] });
        if len(owing) == 0 or len(owed) == 0 {
            break;
        }
        payer = owing[0];
        payee = owed[0];
        amount = min(-left[payer], left[payee]);
        moves.append(Move(payer=payer, payee=payee, cents=amount));
        left[payer] = left[payer] + amount;
        left[payee] = left[payee] - amount;
    }
    return moves;
}

impl zero_sum_groups(people: list[str], balances: dict[str, int]) -> list[list[str]] {
    n = len(people);
    if n == 0 {
        return [];
    }
    if n > 16 {
        return [people];
    }
    size = 1 << n;
    sums: list[int] = [0] * size;
    best: list[int] = [0] * size;
    for mask in range(1, size) {
        low = (mask & -mask).bit_length() - 1;
        sums[mask] = sums[mask ^ (1 << low)] + balances[people[low]];
        top = 0;
        for i in range(n) {
            if (mask & (1 << i)) != 0 and best[mask ^ (1 << i)] > top {
                top = best[mask ^ (1 << i)];
            }
        }
        best[mask] = top + (1 if sums[mask] == 0 else 0);
    }
    groups: list[list[str]] = [];
    current: list[str] = [];
    mask = size - 1;
    while mask != 0 {
        closes = 1 if sums[mask] == 0 else 0;
        for i in range(n) {
            if (mask & (1 << i)) != 0 and best[mask ^ (1 << i)] == best[mask] - closes {
                if closes == 1 and len(current) > 0 {
                    groups.append(current);
                    current = [];
                }
                current.append(people[i]);
                mask = mask ^ (1 << i);
                break;
            }
        }
    }
    if len(current) > 0 {
        groups.append(current);
    }
    return groups;
}
