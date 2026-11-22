import from "@jac/runtime" { Link }
import from store { Note, list_notes, delete_note }

def:pub HomePage -> JsxPage {
    has notes: list[Note] = [];

    can with entry { load(); }

    async def load {
        notes = await list_notes();
    }

    async def remove(id: str) {
        await delete_note(id);
        await load();
    }

    <div>
        <h1>Your Notes</h1>
        {len(notes) == 0 and <p style={dict(color="#666")}>No notes yet. <Link to="/notes/new">Create one</Link>!</p>}
        {len(notes) > 0 and <div style={dict(display="grid", gridTemplateColumns="repeat(auto-fill, minmax(300px, 1fr))", gap="20px", marginTop="20px")}>
            {[
                <div key={jid(n)} style={dict(padding="15px", border="1px solid #ddd", borderRadius="8px", backgroundColor="white", cursor="pointer")} onClick={lambda { }}>
                    <Link to={"/notes/" + jid(n)} style={dict(textDecoration="none", color="inherit")}>
                        <h3 style={dict(margin="0 0 10px 0", color="#333")}>{n.title}</h3>
                        <p style={dict(margin="0 0 15px 0", color="#666", whiteSpace="nowrap", overflow="hidden", textOverflow="ellipsis")}>{n.content}</p>
                    </Link>
                    <button onClick={lambda (e: MouseEvent) { e.preventDefault(); remove(jid(n)); }}
                        style={dict(padding="6px 12px", fontSize="14px", backgroundColor="#ff4444", color="white", border="none", borderRadius="4px")}>
                        Delete
                    </button>
                </div>
                for n in notes
            ]}
        </div>}
    </div>
}
