"""Module-level request counter: total count and per-path counts."""

glob total_count: int = 0;
glob path_counts: dict[str, int] = {};

def record(path: str) {
    total_count += 1;
    if path in path_counts {
        path_counts[path] += 1;
    } else {
        path_counts[path] = 1;
    }
}

def total -> int {
    return total_count;
}

def count_for(path: str) -> int {
    if path in path_counts {
        return path_counts[path];
    }
    return 0;
}

def reset {
    total_count = 0;
    path_counts = {};
}
