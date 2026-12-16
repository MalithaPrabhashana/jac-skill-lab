import sys;
import from jaclang.comptime { reads }
import from stdjac { ByError, ByEvent, ByEventKind, Message }

node Task {
    has title: str,
        done: bool = False;
}

def add_task(title: str) -> str {
    root ++> Task(title=title);
    return "added";
}

sem add_task = "Add a task to the user's list.";
sem add_task.title = "The task, in a few words.";

@reads
def list_tasks -> list[str] {
    return [t.title + (" (done)" if t.done else "") for t in [root --> [?:Task]]];
}

sem list_tasks = "The user's tasks, oldest first.";

def assistant(message: str, history: list[Message]) -> Iterator[ByEvent] by llm(
    tools=[add_task, list_tasks], conversation=history
);

sem assistant = "Keep the user's task list with the tools. Answer in a sentence or two.";
sem assistant.message = "What the user said.";

with entry {
    history: list[Message] = [];
    for line in sys.stdin {
        try {
            for event in assistant(line.strip(), history) {
                if event.kind == ByEventKind.TEXT {
                    print(event.text, end="");
                } elif event.kind == ByEventKind.TOOL_CALL {
                    print(f"[{event.tool} {event.args}]");
                }
            }
            print();
        } except ByError as e {
            print("no answer:", e);
        }
    }
}
