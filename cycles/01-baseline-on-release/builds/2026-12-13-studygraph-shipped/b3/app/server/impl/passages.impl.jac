impl words(text: str) -> list[str] {
    return [singular(w) for w in re.findall(r"[^\W_]+", text.lower()) if w not in COMMON];
}

impl singular(word: str) -> str {
    if len(word) > 3 and word.endswith("s") and word[-2] not in "sui" {
        return word[:-1];
    }
    return word;
}

impl keys(name: str) -> set[str] {
    found: set[str] = set();
    for short in re.findall(r"\(([A-Z][A-Z0-9]{1,6})\)", name) {
        found.add(short.lower());
    }
    bare = re.sub(r"\([A-Z][A-Z0-9]{1,6}\)", " ", name).lower();
    parts = [singular(w) for w in re.findall(r"[^\W_]+|[+#]+", bare)];
    if len(parts) > 1 and parts[0] in {"the", "a", "an"} {
        parts = parts[1:];
    }
    if parts {
        found.add(" ".join(parts));
    }
    return found;
}

impl pieces(text: str, most: int) -> list[str] {
    made: list[str] = [];
    held = "";
    for block in re.split(r"\n\s*\n", text) {
        rest = block.strip();
        while len(rest) > most {
            at = max(rest.rfind("\n", 0, most), rest.rfind(". ", 0, most) + 1);
            if at < most // 3 {
                at = most;
            }
            if held {
                made.append(held);
                held = "";
            }
            made.append(rest[:at].strip());
            rest = rest[at:].strip();
        }
        if not rest {
            continue;
        }
        if held and len(held) + len(rest) + 2 > most {
            made.append(held);
            held = rest;
        } else {
            held = held + "\n\n" + rest if held else rest;
        }
    }
    if held {
        made.append(held);
    }
    return made;
}

impl best(given: list[Passage], query: str, budget: int) -> list[Passage] {
    wanted = set(words(query));
    bags = [words(p.text) for p in given];
    weight: dict[str, float] = {};
    for w in wanted {
        holding = len([b for b in bags if w in b]);
        weight[w] = math.log(1.0 + len(given) / (1.0 + holding));
    }
    scores: list[float] = [];
    for bag in bags {
        total = 0.0;
        for w in wanted {
            n = bag.count(w);
            total += weight[w] * n / (n + 1.0);
        }
        scores.append(total);
    }
    order = sorted(range(len(given)), key=lambda (i: int) -> float { -scores[i] });
    taken: list[int] = [];
    used = 0;
    for i in order {
        size = len(given[i].text);
        if taken and used + size > budget {
            continue;
        }
        taken.append(i);
        used += size;
    }
    return [given[i] for i in sorted(taken)];
}
