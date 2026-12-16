impl when(changed: float) -> str {
    at: any = new(Date, changed * 1000.0);
    now: any = new(Date);
    if at.toDateString() == now.toDateString() {
        return "Today " + at.toLocaleTimeString([], {"hour": "2-digit", "minute": "2-digit"});
    }
    return at.toLocaleDateString([], {"year": "numeric", "month": "short", "day": "numeric"});
}
