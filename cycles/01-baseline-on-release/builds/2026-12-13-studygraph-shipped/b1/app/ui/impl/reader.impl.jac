impl NoteReader(
    course_id: str, note_id: str, title: str, onClose: Callable[[], any]
) -> JsxElement {
    has opened: NotePage | None = None;
    has problem: str = "";

    async def load {
        problem = "";
        try {
            fresh: NotePage = await open_note(course_id, note_id);
            opened = fresh;
        } except RemoteError as e {
            problem = told(e);
        }
    }

    async can with entry {
        await load();
    }

    return <Dialog title={title} onClose={onClose} wide>
        {<Problem message={problem} onRetry={load} /> if problem != "" else None}
        {<Busy label="Opening the note" /> if opened is None and problem == "" else None}
        {(
            <>
                <p className="hint">What StudyGraph read from this note. <a
                        href={opened.file.url()}
                        target="_blank"
                        rel="noreferrer"
                    >Open the original file</a></p>
                <pre className="note-text">{opened.text}</pre>
            </>
                if opened is not None
                else None
        )}
    </Dialog>;
}
