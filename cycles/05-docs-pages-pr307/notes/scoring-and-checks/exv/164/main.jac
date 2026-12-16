node Chat {
    has history: list[Message] = [];
}

def:prot say(message: str) -> Iterator[Piece] {
    chat = Chat();
    found = [root --> [?:Chat]];
    if len(found) > 0 {
        chat = found[0];
    } else {
        root ++> chat;
    }
    try {
        for event in assistant(message, chat.history) {
            if event.kind == ByEventKind.TEXT {
                yield Piece(kind="text", text=event.text);
            } elif event.kind == ByEventKind.TOOL_CALL {
                yield Piece(kind="tool", text=event.tool);
            }
        }
    } except ByError as e {
        yield Piece(kind="error", text=str(e));
    }
}
