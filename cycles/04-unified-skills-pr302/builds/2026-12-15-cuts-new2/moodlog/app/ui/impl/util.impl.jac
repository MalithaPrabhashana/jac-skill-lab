impl today_iso -> str {
    now: any = new(Date);
    m = str(now.getMonth() + 1).zfill(2);
    d = str(now.getDate()).zfill(2);
    return f"{now.getFullYear()}-{m}-{d}";
}

impl mood_face(mood: int) -> str {
    faces = ["", "😞", "🙁", "😐", "🙂", "😄"];
    if mood < 1 or mood > 5 {
        return "·";
    }
    return faces[mood];
}

impl problem_text(err: any) -> str {
    detail: any = err.detail;
    if detail {
        return str(detail);
    }
    return str(err);
}

impl query_tag -> str {
    params: any = new(URLSearchParams, window.location.search);
    v: any = params.get("tag");
    if v {
        return str(v);
    }
    return "";
}

impl show_tag_in_address(tag: str) {
    address = window.location.pathname + (("?tag=" + encodeURIComponent(tag)) if tag != "" else "");
    window.history.replaceState(None, "", address);
}

impl days_back(count: int) -> list[str] {
    days: list[str] = [];
    for back in range(count - 1, -1, -1) {
        d: any = new(Date);
        d.setDate(d.getDate() - back);
        m = str(d.getMonth() + 1).zfill(2);
        dd = str(d.getDate()).zfill(2);
        days.append(f"{d.getFullYear()}-{m}-{dd}");
    }
    return days;
}
