impl load(path: str) -> Board {
    if not os.path.exists(path) {
        return Board();
    }
    with open(path, "r") as f {
        data: dict[str, any] = json.loads(f.read());
    }
    board = Board(next_id=data["next_id"]);
    for item in data["tasks"] {
        t = Task(id=item["id"], title=item["title"], done=item["done"], deps=item["deps"]);
        board.tasks[t.id] = t;
    }
    return board;
}

impl save(path: str, board: Board) {
    data = {
        "next_id": board.next_id,
        "tasks": [
            {"id": t.id, "title": t.title, "done": t.done, "deps": t.deps}
            for t in board.all_tasks()
        ],
    };
    with open(path, "w") as f {
        f.write(json.dumps(data, indent=2));
    }
}
