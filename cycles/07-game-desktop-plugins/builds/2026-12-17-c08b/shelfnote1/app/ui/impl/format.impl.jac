impl when(changed: float) -> str {
    d: any = new(Date, changed * 1000);
    now: any = new(Date);
    if d.toDateString() == now.toDateString() {
        return d.toLocaleTimeString(None, {"hour": "numeric", "minute": "2-digit"});
    }
    return d.toLocaleDateString(None, {"year": "numeric", "month": "short", "day": "numeric"});
}

impl size_label(size: int) -> str {
    if size < 1024 {
        return f"{size} B";
    }
    units = ["KB", "MB", "GB", "TB"];
    value = size / 1024.0;
    i = 0;
    while value >= 1024.0 and i < len(units) - 1 {
        value = value / 1024.0;
        i += 1;
    }
    return f"{round(value, 1)} {units[i]}";
}
