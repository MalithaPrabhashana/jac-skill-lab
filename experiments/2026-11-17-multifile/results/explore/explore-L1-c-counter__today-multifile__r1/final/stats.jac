glob total_count: int = 0;
glob path_counts: dict[str, int] = {};

def record(path: str) {
    total_count += 1;
    path_counts[path] = path_counts.get(path, 0) + 1;
}

def total -> int {
    return total_count;
}

def count_for(path: str) -> int {
    return path_counts.get(path, 0);
}

def reset {
    total_count = 0;
    path_counts.clear();
}
