import from stdjac { ByCall, ByEvent, ByEventKind, ByStreams, ByUsage }

"""An answerer that answers as it goes, without a model: a word at a time."""
obj Echo(ByStreams) {
    def stream(call: ByCall) -> Iterator[ByEvent] {
        words = str(call.args["message"]).split();
        for w in words {
            yield ByEvent(kind=ByEventKind.TEXT, text=w.upper() + " ");
        }
        yield ByEvent(kind=ByEventKind.USAGE, usage=ByUsage(requests=1, output_tokens=len(words)));
        yield ByEvent(kind=ByEventKind.DONE, text=" ".join(words).upper());
    }
}

def shout(message: str) -> Iterator[ByEvent] by Echo();

sem shout = "Say the message again, louder.";

with entry {
    used = ByUsage();
    for event in shout("what a day") {
        if event.kind == ByEventKind.TEXT {
            print("text:", repr(event.text));
        } elif event.kind == ByEventKind.USAGE and event.usage is not None {
            used.add(event.usage);
        } elif event.kind == ByEventKind.DONE {
            print("done:", event.text);
        }
    }
    print(used.requests, used.output_tokens);
}
