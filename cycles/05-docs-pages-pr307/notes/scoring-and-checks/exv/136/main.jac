obj Task {
    has title: str,
        done: bool = False,
        id: str = next_id();
}
