import json;
import os;

obj Task {
    has id: int,
        title: str,
        done: bool = False,
        deps: list[int] = [];
}

obj Store {
    has tasks: list[Task] = [],
        next_id: int = 1;

    def add(title: str) -> Task;
    def find(id: int) -> Task | None;
    def reaches(start: int, target: int) -> bool;
    def depend(id: int, on: int) -> str | None;
    def complete(id: int) -> bool;
    def ready -> list[Task];
    def to_json -> str;
    static def from_json(text: str) -> Store;
    static def load(path: str) -> Store;
    def save(path: str);
}
