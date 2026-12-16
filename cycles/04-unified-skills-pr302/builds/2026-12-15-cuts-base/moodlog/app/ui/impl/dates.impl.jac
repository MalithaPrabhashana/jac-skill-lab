impl two(n: int) -> str {
    return ("0" + str(n)) if n < 10 else str(n);
}

impl iso_of(d: any) -> str {
    y: int = d.getFullYear();
    m: int = d.getMonth() + 1;
    day: int = d.getDate();
    return f"{y}-{two(m)}-{two(day)}";
}

impl today_iso -> str {
    return iso_of(new(Date));
}

impl days_ago_iso(n: int) -> str {
    d: any = new(Date);
    d.setDate(d.getDate() - n);
    return iso_of(d);
}

impl nice_date(day: str) -> str {
    parts = day.split("-");
    if len(parts) != 3 {
        return day;
    }
    d: any = new(Date, int(parts[0]), int(parts[1]) - 1, int(parts[2]));
    shown: str = d.toLocaleDateString(
        None, {"weekday": "short", "year": "numeric", "month": "short", "day": "numeric"}
    );
    return shown;
}

impl short_date(day: str) -> str {
    parts = day.split("-");
    if len(parts) != 3 {
        return day;
    }
    d: any = new(Date, int(parts[0]), int(parts[1]) - 1, int(parts[2]));
    shown: str = d.toLocaleDateString(None, {"month": "short", "day": "numeric"});
    return shown;
}
