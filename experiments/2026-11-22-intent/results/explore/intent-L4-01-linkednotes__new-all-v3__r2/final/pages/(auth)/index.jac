import from "@jac/runtime" { Link }
import from store { Note, create_note, list_notes }

glob cardStyle: dict[str, object] = {
    "background": "#fff", "padding": "20px", "borderRadius": "10px",
    "boxShadow": "0 1px 3px rgba(0,0,0,0.06)", "marginBottom": "24px"
};
glob inputStyle: dict[str, object] = {
    "display": "block", "width": "100%", "padding": "10px",
    "marginBottom": "10px", "border": "1px solid #d1d5db",
    "borderRadius": "6px", "boxSizing": "border-box", "fontFamily": "inherit"
};
glob btnStyle: dict[str, object] = {
    "padding": "9px 16px", "background": "#2563eb", "color": "#fff",
    "border": "none", "borderRadius": "6px", "cursor": "pointer"
};
glob noteCardStyle: dict[str, object] = {
    "background": "#fff", "padding": "16px", "borderRadius": "10px",
    "boxShadow": "0 1px 3px rgba(0,0,0,0.06)", "marginBottom": "12px",
    "listStyle": "none"
};
glob noteLinkStyle: dict[str, object] = {"textDecoration": "none", "color": "inherit"};
glob mutedStyle: dict[str, object] = {"color": "#6b7280"};
glob errorStyle: dict[str, object] = {"color": "#dc2626"};

def:pub HomePage -> JsxPage {
    has notes: list[Note] = [],
        title: str = "",
        content: str = "",
        error: str = "",
        loading: bool = True;

    can with entry { load(); }

    async def load {
        loading = True;
        res: list[Note] = [];
        res = await list_notes();
        rev: list[Note] = [];
        i = len(res) - 1;
        while i >= 0 {
            rev.append(res[i]);
            i -= 1;
        }
        notes = rev;
        loading = False;
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        made: Note | None = None;
        made = await create_note(title, content);
        if made is None {
            error = "A note needs a title.";
            return;
        }
        error = "";
        title = "";
        content = "";
        await load();
    }

    <div>
        <div style={cardStyle}>
            <h2 style={ {"marginTop": "0"} }>New note</h2>
            <form onSubmit={add}>
                <input
                    style={inputStyle}
                    placeholder="Title"
                    value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
                <textarea
                    style={inputStyle}
                    placeholder="Write your note..."
                    value={content}
                    rows={4}
                    onChange={lambda (e: ChangeEvent) { content = e.target.value; }}/>
                {error and <p style={errorStyle}>{error}</p>}
                <button style={btnStyle} type="submit">Add note</button>
            </form>
        </div>

        <h2>Your notes</h2>
        {loading and <p style={mutedStyle}>Loading...</p>}
        {not loading and len(notes) == 0 and <p style={mutedStyle}>No notes yet. Write your first one above.</p>}
        <ul style={ {"padding": "0"} }>
            {[
                <li key={jid(n)} style={noteCardStyle}>
                    <Link to={"/notes/" + jid(n)} style={noteLinkStyle}>
                        <h3 style={ {"margin": "0 0 6px"} }>{n.title}</h3>
                        <p style={ {"margin": "0", "color": "#6b7280"} }>{n.content[:140]}</p>
                    </Link>
                </li>
                for n in notes
            ]}
        </ul>
    </div>
}
