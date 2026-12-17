impl money_text(cents: int) -> str {
    sign = "-" if cents < 0 else "";
    c = abs(cents);
    return f"{sign}{c // 100}.{c % 100:02d}";
}

impl cents_of(text: str) -> int {
    s = "".join(text.split());
    if "," in s and "." not in s and s.count(",") == 1 and len(s.split(",")[1]) in [1, 2] {
        s = s.replace(",", ".");
    } else {
        s = s.replace(",", "");
    }
    parts = s.split(".");
    if len(parts) > 2 or s == "" or s == "." {
        return -1;
    }
    whole = parts[0];
    frac = parts[1] if len(parts) == 2 else "";
    if len(whole) > 9 or len(frac) > 2 {
        return -1;
    }
    for ch in whole + frac {
        if ch not in "0123456789" {
            return -1;
        }
    }
    return int(whole or "0") * 100 + int(frac + "0" * (2 - len(frac)));
}
