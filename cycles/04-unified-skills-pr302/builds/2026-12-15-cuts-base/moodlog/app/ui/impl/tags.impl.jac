impl split_tags(text: str) -> list[str] {
    out: list[str] = [];
    for part in text.replace("#", " ").replace(",", " ").split() {
        name = part.strip().lower();
        if name != "" and name not in out {
            out = out + [name];
        }
    }
    return out;
}

impl TagChips(tags: list[str], onPick: Callable[[str], None] | None = None) -> JsxElement | None {
    if len(tags) == 0 {
        return None;
    }
    return <ul className="tags">
        {[
            <li key={t}>
                {<button type="button" className="tag" onClick={lambda { onPick(t); }}>#{t}</button>
                    if onPick is not None
                    else <span className="tag">#{t}</span>}
            </li>
            for t in tags
        ]}
    </ul>;
}
