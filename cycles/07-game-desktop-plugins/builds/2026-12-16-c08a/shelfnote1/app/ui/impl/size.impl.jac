impl size_text(size: int) -> str {
    if size < 1024 {
        return f"{size} bytes" if size != 1 else "1 byte";
    }
    units = ["KB", "MB", "GB", "TB"];
    amount = size / 1024.0;
    unit = 0;
    while amount >= 1024.0 and unit < len(units) - 1 {
        amount = amount / 1024.0;
        unit += 1;
    }
    return f"{amount:.1f} {units[unit]}";
}
