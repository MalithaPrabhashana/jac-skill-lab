import from stdjac { ByStreams, ByCall, ByEvent, ByEventKind, Message }

glob history: list[Message] = [];

glob talker: dyn ByStreams = llm(conversation=history);

def answer(question: str) -> Iterator[ByEvent] by talker;

obj Scripted(ByStreams) {
    has reply: str,
        conversation: list[Message] = [],
        seen: int = 0;

    def stream(call: ByCall) -> Iterator[ByEvent] {
        self.seen = len(self.conversation);
        yield ByEvent(kind=ByEventKind.TEXT, text=self.reply);
        yield ByEvent(kind=ByEventKind.DONE);
    }
}

test "the chat prints what the stand-in says" {
    s = Scripted(reply="hello", conversation=history);
    talker = s;
    said = "".join([e.text for e in answer("hi") if e.kind == ByEventKind.TEXT]);
    assert said == "hello";
}
