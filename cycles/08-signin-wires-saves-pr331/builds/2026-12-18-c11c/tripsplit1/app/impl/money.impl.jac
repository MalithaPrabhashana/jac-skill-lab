impl parse_amount(text: str) -> int {
    cents = cents_of(text);
    if cents < 0 {
        raise ValueError(f"'{text.strip()}' is not an amount, such as 12.50");
    }
    return cents;
}

impl split_equal(total: int, n: int) -> list[int] {
    if n <= 0 {
        raise ValueError("an amount is shared by at least one member");
    }
    base = total // n;
    extra = total - base * n;
    return [base + (1 if i < extra else 0) for i in range(n)];
}

impl zero_sum_groups(names: list[str], vals: list[int]) -> list[list[int]] {
    n = len(vals);
    if n > EXACT_LIMIT {
        return [list(range(n))];
    }
    size = 1 << n;
    sums = [0] * size;
    best = [0] * size;
    for mask in range(1, size) {
        top = 0;
        for i in range(n) {
            bit = 1 << i;
            if mask & bit {
                sums[mask] = sums[mask ^ bit] + vals[i];
                if best[mask ^ bit] > top {
                    top = best[mask ^ bit];
                }
            }
        }
        best[mask] = top + (1 if sums[mask] == 0 else 0);
    }
    order: list[int] = [];
    mask = size - 1;
    while mask {
        pick = -1;
        for i in range(n) {
            bit = 1 << i;
            if mask & bit and (pick < 0 or best[mask ^ bit] > best[mask ^ (1 << pick)]) {
                pick = i;
            }
        }
        order.append(pick);
        mask = mask ^ (1 << pick);
    }
    order.reverse();
    groups: list[list[int]] = [];
    current: list[int] = [];
    running = 0;
    for i in order {
        current.append(i);
        running += vals[i];
        if running == 0 {
            groups.append(current);
            current = [];
        }
    }
    if current {
        groups.append(current);
    }
    return groups;
}

impl settle_up(balances: dict[str, int]) -> list[tuple[str, str, int]] {
    if sum(balances.values()) != 0 {
        raise ValueError("balances that do not add up to zero cannot be settled");
    }
    names = sorted([k for k in balances if balances[k] != 0]);
    vals = [balances[k] for k in names];
    out: list[tuple[str, str, int]] = [];
    for group in zero_sum_groups(names, vals) {
        left = list(vals);
        debtors = sorted([i for i in group if vals[i] < 0], key=lambda (i: int) -> int { vals[i] });
        creditors = sorted(
            [i for i in group if vals[i] > 0], key=lambda (i: int) -> int { -vals[i] }
        );
        (di, ci) = (0, 0);
        while di < len(debtors) and ci < len(creditors) {
            (d, c) = (debtors[di], creditors[ci]);
            amount = min(-left[d], left[c]);
            out.append((names[d], names[c], amount));
            left[d] += amount;
            left[c] -= amount;
            if left[d] == 0 {
                di += 1;
            }
            if left[c] == 0 {
                ci += 1;
            }
        }
    }
    return sorted(out, key=lambda (x: tuple[str, str, int]) -> str { x[0] + "\n" + x[1] });
}
