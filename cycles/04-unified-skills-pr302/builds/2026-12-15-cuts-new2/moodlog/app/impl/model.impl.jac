impl clean_tags(raw: list[str]) -> list[str] {
    seen: list[str] = [];
    for t in raw {
        name = t.strip().lstrip("#").strip().lower();
        if name != "" and name not in seen {
            seen.append(name);
        }
    }
    return seen;
}

impl split_tags(text: str) -> list[str] {
    return clean_tags(text.replace(";", ",").split(","));
}

impl day_problem(day: str) -> str {
    parts = day.split("-");
    if len(day) != 10 or len(parts) != 3 or not all([p.isdigit() for p in parts]) {
        return "pick a date (YYYY-MM-DD)";
    }
    (y, m, d) = (int(parts[0]), int(parts[1]), int(parts[2]));
    lengths = [
        31,
        29 if (y % 4 == 0 and (y % 100 != 0 or y % 400 == 0)) else 28,
        31,
        30,
        31,
        30,
        31,
        31,
        30,
        31,
        30,
        31,
    ];
    if y < 1900 or m < 1 or m > 12 or d < 1 or d > lengths[m - 1] {
        return f"'{day}' is not a date";
    }
    return "";
}

impl mood_problem(mood: int) -> str {
    if mood < 1 or mood > 5 {
        return "a mood is from 1 to 5";
    }
    return "";
}

impl mood_label(mood: int) -> str {
    labels = ["", "awful", "bad", "okay", "good", "great"];
    if mood < 1 or mood > 5 {
        return "?";
    }
    return labels[mood];
}
