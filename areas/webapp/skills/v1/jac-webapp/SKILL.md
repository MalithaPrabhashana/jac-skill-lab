---
name: jac-webapp
description: Load before building or fixing a full-stack Jac web app (jac.toml kind = "web-app") - server functions and walkers as the API, data on the graph, client components with state, forms and events, the client calling the server, and checking the app in a browser. For login, per-user data or several pages also load jac-webapp-auth-pages.
---

# Jac web app (jac 0.39)

No docs or examples are installed; do not search jac's install folder. This is the whole shape.

## A complete app (runs as is)

`store.jac` (server):

```jac
node Note {
    has text: str,
        done: bool = False;
}

def:pub add_note(text: str) -> Note | None {
    if not text.strip() { return None; }
    return root ++> Note(text=text.strip());
}

def:pub list_notes -> list[Note] {
    return [root -->][?:Note];
}

def:pub remove_note(note_id: str) -> bool {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            del n;
            return True;
        }
    }
    return False;
}

walker:pub OpenNotes {
    has reports: list[Note] = [];

    can start with Root entry { visit [-->][?:Note]; }
    can each with Note entry {
        if not here.done { report here; }
    }
}
```

`main.jac` (imports the server module, exports the page):

```jac
import from store { Note, add_note, list_notes, remove_note, OpenNotes }

def:pub app -> JsxElement {
    has notes: list[Note] = [],
        open: int = 0,
        text: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        notes = await list_notes();
        res = root spawn OpenNotes();
        open = len(res.reports);
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        made: Note | None = None;
        made = await add_note(text);
        if made is None {
            error = "Not added";
            return;
        }
        error = "";
        text = "";
        await load();
    }

    async def remove(id: str) {
        await remove_note(id);
        await load();
    }

    <div>
        <form onSubmit={add}>
            <input placeholder="Note" value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}/>
            <button type="submit">Add</button>
        </form>
        {error and <p>{error}</p>}
        <p>{open} open</p>
        <ul>
            {[
                <li key={jid(n)}>
                    {n.text}
                    <button onClick={lambda { remove(jid(n)); }}>Delete</button>
                </li>
                for n in notes
            ]}
        </ul>
    </div>
}
```

Split the client into more files freely: `import from .components.NoteList { NoteList }`.

## Server rules

- A server module nothing imports is not served (calls get 405): import every endpoint module in `main.jac`.
- `def:pub`/`walker:pub` are served to anyone; plain `def`/`walker` and `:priv` are never served.
- Nodes linked from `root` persist across reloads and restarts. `[root -->][?:T]` keeps insertion order.
- Delete with `del node;`. Ids: `jid(node)` on both sides; find a node by looping and comparing.
- Walker results: `(root spawn W(a=1)).reports`, with the parentheses; `root spawn W().reports` is E1114. Walker inputs are `has` fields, passed as keywords.

## Client rules

- Server calls are async: `x = await f(...)` inside an `async def`; spawning a walker there awaits by itself.
- Conditional JSX: `{cond and <p>..</p>}` or `{<A/> if cond else <B/>}`. A bare `if cond { <A/> } else { <B/> }` inside JSX passes `jac check` but shows the words and both branches.
- Numbers from an input: `int(s.strip())` after `s.strip().isdigit()`; `parseInt(s)` is typed `float` (E1053 into an `int`).
- A callback prop: `onDone: Callable[[], None]`.

## Run and check

```bash
jac check . && jac build
jac run main.jac > /tmp/serve.log 2>&1 &      # page and API on :8000
until curl -s -o /dev/null localhost:8000; do sleep 1; done
jac browse open http://localhost:8000/
jac browse fill 'input[placeholder="Note"]' "milk"
jac browse click 'button[type=submit]'
jac browse get text body
jac browse close
pkill -f jac-real                             # the server process is jac-real
```

`pkill -f "jac run"` does not stop it. Stop your server before you finish.
