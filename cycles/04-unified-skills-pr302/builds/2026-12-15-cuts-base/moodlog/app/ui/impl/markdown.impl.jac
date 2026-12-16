impl use_markdown -> MarkdownKit {
    has ready: bool = False;
    has problem: str = "";
    has render: Ref[any] = Ref(None);

    async can with entry {
        try {
            got: any = await loadMarkdown();
            render.current = got;
            ready = True;
        } except Exception as err {
            problem = failureText(err, "marked");
        }
    }

    return MarkdownKit(ready=ready, problem=problem, render=render);
}

impl NoteView(text: str, empty: str = "No note.") -> JsxElement {
    kit = use_markdown();
    blank = text.strip() == "";
    html: str = kit.render.current(text) if kit.ready and not blank else "";

    if blank {
        return <p className="muted note-empty">{empty}</p>;
    }
    if kit.problem != "" {
        return <div>
            <p className="notice" role="status">
                Markdown formatting is unavailable: {kit.problem} The note is shown as plain text.
            </p>
            <div className="note plain">{text}</div>
        </div>;
    }
    if not kit.ready {
        return <div className="note plain">{text}</div>;
    }
    return <div className="note markdown">{unsafe_html(html)}</div>;
}
