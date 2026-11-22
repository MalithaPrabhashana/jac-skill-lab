import from models { Note }

def:pub NoteDetail(
    note: Note | None,
    related: list[Note],
    on_back: Callable[[], None],
    on_save: Callable[[str, str], None],
    on_link: Callable[[str, str, str], None],
    on_summarize: Callable[[str], None],
    on_ask: Callable[[str], None],
    summary: str = "",
    answer: str = "",
    is_loading: bool = False
) -> JsxElement {
    has title: str = "",
        content: str = "",
        link_target: str = "",
        link_desc: str = "",
        question: str = "";

    can with entry {
        if note is not None {
            title = note.title;
            content = note.content;
        }
    }

    <div class="note-detail">
        <div class="detail-header">
            <button onClick={lambda { on_back(); }}>← Back</button>
            {note and <h2>{title}</h2>}
            {not note and <h2>New Note</h2>}
        </div>

        {note and <div class="detail-content">
            <div class="note-editor">
                <input
                    type="text"
                    placeholder="Note title"
                    value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                />
                <textarea
                    placeholder="Note content"
                    value={content}
                    onChange={lambda (e: ChangeEvent) { content = e.target.value; }}
                />
                <button onClick={lambda {
                    on_save(jid(note), title);
                }} disabled={is_loading}>Save</button>
            </div>

            <div class="ai-features">
                <div class="summarize">
                    <h3>Summary</h3>
                    <button onClick={lambda { on_summarize(jid(note)); }} disabled={is_loading}>
                        Summarize
                    </button>
                    {summary and <p>{summary}</p>}
                </div>

                <div class="ask-ai">
                    <h3>Ask AI</h3>
                    <div>
                        <input
                            type="text"
                            placeholder="Ask a question..."
                            value={question}
                            onChange={lambda (e: ChangeEvent) { question = e.target.value; }}
                        />
                        <button onClick={lambda {
                            on_ask(question);
                            question = "";
                        }} disabled={is_loading}>Ask</button>
                    </div>
                    {answer and <p>{answer}</p>}
                </div>
            </div>

            <div class="related-notes">
                <h3>Related Notes</h3>
                {related and <ul>
                    {[
                        <li key={jid(r)}>
                            <strong>{r.title if r.title else "Untitled"}</strong>
                            <p>{r.content[0:80]}</p>
                        </li>
                        for r in related
                    ]}
                </ul>}
                {not related and <p>No related notes yet.</p>}
            </div>

            <div class="link-notes">
                <h3>Link to Another Note</h3>
                <div>
                    <input
                        type="text"
                        placeholder="Note ID to link to"
                        value={link_target}
                        onChange={lambda (e: ChangeEvent) { link_target = e.target.value; }}
                    />
                    <input
                        type="text"
                        placeholder="Link description (optional)"
                        value={link_desc}
                        onChange={lambda (e: ChangeEvent) { link_desc = e.target.value; }}
                    />
                    <button onClick={lambda {
                        on_link(jid(note), link_target, link_desc);
                        link_target = "";
                        link_desc = "";
                    }} disabled={is_loading}>Link</button>
                </div>
            </div>
        </div>}

        {not note and <div class="note-editor">
            <input
                type="text"
                placeholder="Note title"
                value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
            />
            <textarea
                placeholder="Note content"
                value={content}
                onChange={lambda (e: ChangeEvent) { content = e.target.value; }}
            />
            <button onClick={lambda {
                on_save("", title);
            }} disabled={is_loading}>Create Note</button>
        </div>}
    </div>
}
