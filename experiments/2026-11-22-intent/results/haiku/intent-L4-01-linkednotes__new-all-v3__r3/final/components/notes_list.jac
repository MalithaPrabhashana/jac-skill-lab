import from models { Note }

def:pub NotesList(
    notes: list[Note],
    on_select: Callable[[str], None],
    on_new: Callable[[], None],
    on_delete: Callable[[str], None]
) -> JsxElement {
    <div class="notes-list">
        <div class="list-header">
            <h2>Notes</h2>
            <button onClick={lambda { on_new(); }}>+ New Note</button>
        </div>
        {notes and <ul>
            {[
                <li key={jid(n)} onClick={lambda { on_select(jid(n)); }}>
                    <div class="note-item">
                        <h3>{n.title if n.title else "Untitled"}</h3>
                        <p>{n.content[0:100]}</p>
                    </div>
                    <button onClick={lambda (e: MouseEvent) {
                        e.stopPropagation();
                        on_delete(jid(n));
                    }}>✕</button>
                </li>
                for n in notes
            ]}
        </ul>}
        {not notes and <p class="empty">No notes yet. Create your first note!</p>}
    </div>
}
