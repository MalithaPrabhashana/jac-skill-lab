impl mood_name(mood: int) -> str {
    return MOOD_NAMES[mood] if 1 <= mood and mood <= 5 else "?";
}

impl mood_face(mood: int) -> str {
    return MOOD_FACES[mood] if 1 <= mood and mood <= 5 else "·";
}

impl mood_color(mood: int) -> str {
    return MOOD_COLORS[mood] if 1 <= mood and mood <= 5 else "#999999";
}

impl two(n: int) -> str {
    return ("0" + str(n)) if n < 10 else str(n);
}

impl iso_of(d: any) -> str {
    y: int = d.getFullYear();
    m: int = d.getMonth();
    n: int = d.getDate();
    return f"{y}-{two(m + 1)}-{two(n)}";
}

impl today_text -> str {
    return iso_of(new(Date));
}

impl pretty_day(day: str) -> str {
    d: any = new(Date, day + "T12:00:00");
    text: str = d.toLocaleDateString(
        "en-GB", {"weekday": "short", "day": "numeric", "month": "short", "year": "numeric"}
    );
    return text;
}

impl MoodBadge(mood: int, big: bool = False) -> JsxElement {
    return <span
        className={"mood-badge" + (" big" if big else "")}
        style={{"--mood": mood_color(mood)}}
        title={f"Mood {mood} of 5: {mood_name(mood)}"}
    >
        <span className="face" aria-hidden="true">{mood_face(mood)}</span>
        <span className="label">{mood} · {mood_name(mood)}</span>
    </span>;
}

impl TagChip(
    tag: str, active: bool = False, onPick: Callable[[str], None] | None = None
) -> JsxElement {
    if onPick is None {
        return <span className="tag">#{tag}</span>;
    }
    pick = onPick;
    return <button
        type="button"
        className={"tag" + (" active" if active else "")}
        aria-pressed={active}
        onClick={lambda (e: any) {
            e.preventDefault();
            e.stopPropagation();
            pick(tag);
        }}
    >#{tag}</button>;
}
