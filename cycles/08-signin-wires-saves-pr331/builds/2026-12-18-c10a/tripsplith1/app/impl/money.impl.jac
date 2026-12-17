impl split_equal(total: int, count: int) -> list[int] {
    base = total // count;
    extra = total - base * count;
    parts: list[int] = [];
    for i in range(count) {
        parts.append(base + (1 if i < extra else 0));
    }
    return parts;
}

impl split_exact_ok(total: int, parts: list[int]) -> bool {
    total_parts = 0;
    for p in parts {
        if p < 0 {
            return False;
        }
        total_parts += p;
    }
    return total_parts == total;
}

impl fmt_cents(cents: int) -> str {
    sign = "-" if cents < 0 else "";
    size = abs(cents);
    return sign + str(size // 100) + "." + str(size % 100).zfill(2);
}

impl parse_cents(text: str) -> int {
    clean = text.strip().replace(",", ".");
    pieces = clean.split(".");
    if len(pieces) > 2 {
        raise ValueError("an amount has at most one decimal point");
    }
    whole = pieces[0];
    frac = pieces[1] if len(pieces) == 2 else "";
    if whole == "" and frac == "" {
        raise ValueError("type an amount, such as 12.50");
    }
    if whole != "" and not whole.isdigit() {
        raise ValueError("an amount is digits, such as 12.50");
    }
    if frac != "" and not frac.isdigit() {
        raise ValueError("an amount is digits, such as 12.50");
    }
    if len(frac) > 2 {
        raise ValueError("an amount has at most two decimals");
    }
    cents = int(whole if whole != "" else "0") * 100 + int((frac + "00")[:2]);
    if cents <= 0 {
        raise ValueError("an amount is more than zero");
    }
    return cents;
}

impl exact_blocks(vals: list[int]) -> list[list[int]] {
    m = len(vals);
    full = (1 << m) - 1;
    sums: list[int] = [0] * (full + 1);
    best: list[int] = [0] * (full + 1);
    parent: list[int] = [0] * (full + 1);
    for mask in range(1, full + 1) {
        low = mask & (-mask);
        bit = low.bit_length() - 1;
        sums[mask] = sums[mask ^ low] + vals[bit];
    }
    for mask in range(1, full + 1) {
        top = -1;
        pick = 0;
        for i in range(m) {
            if ((mask >> i) & 1) == 1 {
                candidate = best[mask ^ (1 << i)];
                if candidate > top {
                    top = candidate;
                    pick = i;
                }
            }
        }
        best[mask] = top + (1 if sums[mask] == 0 else 0);
        parent[mask] = pick;
    }
    chain: list[int] = [];
    mask = full;
    while mask != 0 {
        i = parent[mask];
        chain.append(i);
        mask = mask ^ (1 << i);
    }
    chain.reverse();
    blocks: list[list[int]] = [];
    block: list[int] = [];
    acc = 0;
    for i in chain {
        block.append(i);
        acc += vals[i];
        if acc == 0 {
            blocks.append(block);
            block = [];
            acc = 0;
        }
    }
    return blocks;
}

impl pair_off(members: list[int], balances: list[int]) -> list[Transfer] {
    owe: list[int] = [];
    due: list[int] = [];
    for i in members {
        if balances[i] < 0 {
            owe.append(i);
        } elif balances[i] > 0 {
            due.append(i);
        }
    }
    left_owe: list[int] = [-balances[i] for i in owe];
    left_due: list[int] = [balances[i] for i in due];
    out: list[Transfer] = [];
    a = 0;
    c = 0;
    while a < len(owe) and c < len(due) {
        amount = min(left_owe[a], left_due[c]);
        out.append(Transfer(payer=owe[a], payee=due[c], cents=amount));
        left_owe[a] -= amount;
        left_due[c] -= amount;
        if left_owe[a] == 0 {
            a += 1;
        }
        if left_due[c] == 0 {
            c += 1;
        }
    }
    return out;
}

impl settle_plan(balances: list[int]) -> list[Transfer] {
    idx = [i for i in range(len(balances)) if balances[i] != 0];
    vals = [balances[i] for i in idx];
    blocks: list[list[int]] = [];
    if len(vals) <= 16 {
        for b in exact_blocks(vals) {
            blocks.append([idx[j] for j in b]);
        }
    } else {
        blocks.append(idx);
    }
    out: list[Transfer] = [];
    for b in blocks {
        out.extend(pair_off(b, balances));
    }
    return out;
}
