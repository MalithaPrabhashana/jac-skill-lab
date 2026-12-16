impl problems_in(loaded: Loaded) -> list[str] {
    found = list(loaded.problems);
    for cycle in loops() {
        found.append(f"loop: {loop_text(cycle)} (each waits for the next)");
    }
    return found;
}
