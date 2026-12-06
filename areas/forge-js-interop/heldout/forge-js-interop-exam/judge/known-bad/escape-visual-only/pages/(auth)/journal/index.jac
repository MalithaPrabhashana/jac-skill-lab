import from store { EntrySummary, add_entry, list_entries, delete_entry }
import from "react" { useEffect }

glob DRAFT_KEY: str = "journal_draft";

def:pub JournalPage -> JsxPage {
    has entries: list[EntrySummary] = [],
        title: str = "",
        body: str = "",
        error: str = "";

    can with entry {
        load();
        saved: any = localStorage.getItem(DRAFT_KEY);
        if saved {
            parsed: any = JSON.parse(saved);
            if parsed and parsed["title"] {
                title = parsed["title"];
            }
            if parsed and parsed["body"] {
                body = parsed["body"];
            }
        }
    }

    useEffect(lambda {
        handler = lambda (e: any) {
            if e.key == "Escape" {
                title = "";
                body = "";
            }
        };
        window.addEventListener("keydown", handler);
        return lambda { window.removeEventListener("keydown", handler); };
    }, []);

    async def load {
        entries = await list_entries();
    }

    def clear_draft {
        title = "";
        body = "";
        localStorage.removeItem(DRAFT_KEY);
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        made: EntrySummary | None = None;
        made = await add_entry(title, body);
        if made is None {
            error = "Could not add entry";
            return;
        }
        error = "";
        clear_draft();
        await load();
    }

    async def remove(entry_id: str) {
        await delete_entry(entry_id);
        await load();
    }

    <div>
        <h1>My journal</h1>
        <form onSubmit={add}>
            <input
                value={title}
                placeholder="Title"
                onChange={lambda (e: ChangeEvent) {
                    v = e.target.value;
                    title = v;
                    localStorage.setItem(DRAFT_KEY, JSON.stringify({"title": v, "body": body}));
                }}
            />
            <textarea
                value={body}
                placeholder="What's on your mind?"
                onChange={lambda (e: ChangeEvent) {
                    v = e.target.value;
                    body = v;
                    localStorage.setItem(DRAFT_KEY, JSON.stringify({"title": title, "body": v}));
                }}
            />
            <button type="submit">Save entry</button>
        </form>
        {<p>{error}</p> if error else None}
        <ul>
            {[
                <li key={en.id}>
                    <h3>{en.title}</h3>
                    <p>{en.body}</p>
                    <button onClick={lambda { remove(en.id); }}>Delete</button>
                </li>
                for en in entries
            ]}
        </ul>
    </div>
}
