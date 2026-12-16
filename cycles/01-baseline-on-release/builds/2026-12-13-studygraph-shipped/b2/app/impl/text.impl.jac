impl name_key(name: str) -> str {
    words = re.sub(r"[^a-z0-9+#]+", " ", name.lower()).split();
    kept: list[str] = [];
    for w in words {
        if w in ["the", "a", "an"] and len(words) > 1 {
            continue;
        }
        if len(w) > 3
            and w.endswith("s")
            and not w.endswith("ss")
            and not w.endswith("us")
            and not w.endswith("is")
        {
            kept.append(w[:-1]);
        } else {
            kept.append(w);
        }
    }
    return " ".join(kept);
}

impl name_keys(name: str) -> list[str] {
    keys = [name_key(name)];
    found = re.match(r"^(.+?)\s*\(([^()]+)\)\s*$", name);
    if found is not None {
        outer = str(found.group(1));
        inner = str(found.group(2));
        if outer.isupper() or inner.isupper() {
            keys = keys + [name_key(outer), name_key(inner)];
        }
    }
    return [k for k in keys if k != ""];
}

impl same_name(a: str, b: str) -> bool {
    theirs = name_keys(b);
    for k in name_keys(a) {
        if k in theirs {
            return True;
        }
    }
    return False;
}

impl pieces(text: str, most: int) -> list[str] {
    made: list[str] = [];
    held = "";
    for raw in text.split("\n") {
        line = raw;
        while len(line) > most {
            cut = line.rfind(" ", 0, most);
            if cut <= 0 {
                cut = most;
            }
            if held.strip() != "" {
                made.append(held.strip());
                held = "";
            }
            made.append(line[:cut].strip());
            line = line[cut:];
        }
        if len(held) + len(line) + 1 > most and held.strip() != "" {
            made.append(held.strip());
            held = "";
        }
        held = held + line + "\n";
    }
    if held.strip() != "" {
        made.append(held.strip());
    }
    return made;
}

impl terms(text: str) -> list[str] {
    return [w for w in name_key(text).split() if w not in DULL];
}

impl rank(query: str, passages: list[str]) -> list[int] {
    wanted = set(terms(query));
    bags = [terms(p) for p in passages];
    spread: dict[str, int] = {};
    for b in bags {
        for w in set(b) & wanted {
            spread[w] = spread.get(w, 0) + 1;
        }
    }
    scores: list[float] = [];
    for b in bags {
        total = 0.0;
        for w in wanted {
            seen = b.count(w);
            if seen > 0 {
                rare = math.log(1.0 + len(bags) / spread[w]);
                total += rare * seen * 2.2 / (seen + 1.2 * (0.4 + 0.6 * len(b) / 120.0));
            }
        }
        scores.append(total);
    }
    return sorted(
        [i for i in range(len(passages)) if scores[i] > 0.0],
        key=lambda (i: int) -> float { -scores[i] },
    );
}

impl cited(answer: str) -> list[int] {
    found: list[int] = [];
    for m in re.finditer(r"\[(\d{1,3}(?:\s*,\s*\d{1,3})*)\]", answer) {
        for part in str(m.group(1)).split(",") {
            n = int(part);
            if n not in found {
                found.append(n);
            }
        }
    }
    return found;
}
