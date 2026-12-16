obj Task {
    has id: int,
        title: str,
        done: bool = False,
        deps: list[int] = [];
}

obj Board {
    has tasks: dict[int, Task] = {},
        next_id: int = 1;

    def add(title: str) -> Task;
    def get(task_id: int) -> Task;
    def depend(task_id: int, on: int);
    def complete(task_id: int);
    def leads_to(start: int, target: int) -> bool;
    def ready -> list[Task];
    def all_tasks -> list[Task];
}
