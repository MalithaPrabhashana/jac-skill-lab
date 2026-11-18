import from stats { total, count_for }

def summary(paths: list[str]) -> str {
    parts: list[str] = [f"{p}={count_for(p)}" for p in paths];
    return f"total={total()} (" + ", ".join(parts) + ")";
}
