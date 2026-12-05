# Jac skills, already loaded

Everything below is the full text of every Jac skill available here. You have already read it; you do not need to open these skills again.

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

---


# Login, per-user data and pages in a Jac web app (jac 0.39)

## Per-user data (server)

```jac
node Task { has title: str; }

def:protect add_task(title: str) -> Task {
    return root ++> Task(title=title);
}

walker:protect ListTasks {
    has reports: list[Task] = [];
    can start with Root entry { visit [-->][?:Task]; }
    can each with Task entry { report here; }
}
```

- `:protect` = logged-in callers only (anonymous gets 401), and `root` is that user's own root, so each user sees only their data. Use `:protect`, not `:priv` (never served).

## Sign-up, log-in, log-out (client)

```jac
import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn, SignupResult }

def:pub Login(onDone: Callable[[], None]) -> JsxElement {
    has username: str = "",
        password: str = "",
        error: str = "";

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        onDone();
    }

    async def signUp {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div>
        <input placeholder="Username" value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
        <input placeholder="Password" type="password" value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
        <button onClick={lambda { signUp(); }}>Sign up</button>
        <button onClick={lambda { logIn(); }}>Log in</button>
        {error and <p>{error}</p>}
    </div>
}
```

- `jacSignup` creates the account but does not log in: call `jacLogin` after it.
- Pre-declare the variable that receives an `await` (`ok: bool = False;`), as above.
- Passwords need 8+ characters and must not be common.
- One page app: `has loggedIn: bool = jacIsLoggedIn();` then show `<Login onDone={lambda { loggedIn = True; }}/>` or the app. The login survives a reload. `jacLogout()` is not async.

## Pages (file-based routing)

```
main.jac                      def:pub app(children: any) -> JsxElement { return <>{children}</>; }
pages/layout.jac              def:pub Shell -> JsxLayout { ... <Outlet/> ... }   wraps every page
pages/login.jac               /login
pages/(auth)/index.jac        /                 (auth)/ = login required, else redirect to /login
pages/(auth)/items/[id].jac   /items/:id
```

- A page exports `def:pub Name -> JsxPage`; the file path is the URL, the group `(auth)` adds nothing to it.
- With `pages/`, `app` must take `children` as above; the one-page `def:pub app -> JsxElement` drops every route.
- `main.jac` still imports the server modules.

```jac
import from "@jac/runtime" { Link, Outlet, useParams, useNavigate, jacIsLoggedIn, jacLogout }
import from store { Item, get_item }

def:pub ItemPage -> JsxPage {
    has item: Item | None = None;

    params = useParams();
    itemId: str = params["id"];
    nav = useNavigate();

    can with [itemId] entry { load(); }

    async def load {
        item = await get_item(itemId);
    }

    <div>
        <Link to="/">Back</Link>
        <p>{item.name if item else ""}</p>
        <button onClick={lambda { jacLogout(); nav("/login"); }}>Log out</button>
    </div>
}
```

- `params["id"]`, not `params.id`. Call `useNavigate()` at the top of the component, `nav("/path")` in handlers. Use `<Link to=...>`, not `<a href>`.
- Going from `/items/a` to `/items/b` (a `<Link>` to another item) keeps the same page component, so `can with entry` does not run again and the old item stays on screen. Load with `can with [itemId] entry`, which runs again whenever `itemId` changes.

A header shown only while logged in goes in the one layout:

```jac
import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div>
        {loggedIn and <nav>
            <Link to="/">Home</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
```

- The layout stays mounted from page to page, so it rechecks the login on every path change (`[loc.pathname]`); read once, it is still wrong after logging in or out.
- Only one layout: `pages/layout.jac` and `pages/(auth)/layout.jac` both cover `/`, and `jac build` fails with "Layout collision" (`jac check .` passes).

---


# Jac graph rules (jac 0.39)

Jac is not Python: blocks use `{ }`, statements end with `;`, every parameter, return and `has` field is typed.

- Every edge names its endpoints with a double-dash arrow: `edge Follows: User --> User { has since: int = 0; }`. `edge E {}` is E2086; `User -> User` does not parse.
- Connect with a typed edge: `a +>:Follows(since=2020):+> b;`
- Out-neighbours `[a ->:Follows:->]`, in-neighbours `[a <-:Follows:<-]`.
- Filter on edge fields: `[a ->:Follows:since >= 2020:->]`. Several conditions are separated by commas, not `and`: `[a ->:Follows:active == True, since >= 2020:->]`. Compare booleans explicitly, `active == True`: the bare `:active:` form passes `jac check` but crashes `jac run`, even though warning W2075 suggests it.
- Narrow by node type with `[a -->][?:Post]`. Backtick filters like `(\`?Post)` and `-->:E:-->` are old syntax and do not parse.
- Edge objects: `[edge a ->:Follows:->]` (read `e.since`). Delete edges: `del [edge a ->:Follows:since < 2000:->];`
- Walker with cycle guard, then read its fields after spawning:
  `walker Reach { has seen: list[User] = []; can step with User entry { if here in self.seen { skip; } self.seen.append(here); visit [here ->:Follows:->]; } }`
  `w = Reach(); a spawn w; print(len(w.seen));`
- In a walker `here` is the current node and `self` the walker. `visit` takes nodes or edges, never names or strings.
- A walker ability on the root node is `with Root entry` (capital R); `root` is the value.
- Reserved words cannot be variable names: `walker`, `node`, `edge`, `root`, `here`, `visitor`, `visit`, `skip`, `spawn`.
- Imports: `import from main { User, feed }` has no trailing semicolon; `import os;` does.
- Parameterise generic types: `list[Task]`, `dict[str, int]`. Bare `list` or `dict` is E1036.
- Lambdas: `lambda (p: Post) -> int { return -p.ts; }`. Python's `lambda p: ...` does not parse.
- Optional fields: check before use, `if self.ticket is not None { here +>:Holds:+> self.ticket; }`.
- `root` persists between `jac run` calls (stored in `.jac/data`): anything you attach to `root` is still there next run. Build demo graphs on fresh nodes, or check for existing ones first.

## Worked example (runs as is)

```jac
node User { has name: str; }
node Post { has text: str; has ts: int; }
edge Follows: User --> User { has since: int = 0; has active: bool = True; }
edge Authored: User --> Post {}

walker Reach {
    has seen: list[User] = [];
    can step with User entry {
        if here in self.seen { skip; }
        self.seen.append(here);
        visit [here ->:Follows:->];
    }
}

def followers(u: User) -> list[str] {
    return sorted([f.name for f in [u <-:Follows:<-]]);
}

def feed(u: User) -> list[str] {
    posts: list[Post] = [];
    for f in [u ->:Follows:active == True:->] {
        posts.extend([f ->:Authored:->]);
    }
    return [p.text for p in sorted(posts, key=lambda (p: Post) -> int { return -p.ts; })];
}

def unfollow_old(u: User, year: int) -> int {
    n = len([edge u ->:Follows:since < year:->]);
    del [edge u ->:Follows:since < year:->];
    return n;
}

with entry:__main__ {
    a = User(name="a"); b = User(name="b"); c = User(name="c");
    a +>:Follows(since=2019):+> b;
    a +>:Follows(since=2022):+> c;
    c +>:Follows():+> a;                      # cycle
    b +>:Authored:+> Post(text="old", ts=1);
    c +>:Authored:+> Post(text="new", ts=2);
    print(feed(a));                           # ['new', 'old']
    print(followers(a));                      # ['c']
    w = Reach(); a spawn w;
    print(len(w.seen) - 1);                   # 2 reachable, cycle handled
    print(unfollow_old(a, 2020));             # 1
}
```

Check with `jac check main.jac`, then `jac run main.jac`.

---


# Jac byLLM API sheet (jac 0.39)

Jac is not Python: blocks use `{ }`, statements end with `;`, every parameter, return and `has` field is typed.

```jac
import from jaclang.byllm.lib { MockLLM, MockToolCall, OutputConversionError }

enum Priority { LOW, HIGH }
obj Triage { has priority: Priority; has summary: str; has owner: str | None = None; }
sem Triage.summary = "One sentence, under 20 words.";

# offline model, declared after the types its outputs use; a real one is Model(model_name="gpt-4o")
glob llm = MockLLM(outputs=[Triage(priority=Priority.LOW, summary="A demo.") for _ in range(20)]);

def triage(ticket: str) -> Triage by llm();          # no body: the model produces a Triage
sem triage = "Triage a customer support ticket.";
sem triage.ticket = "The ticket text.";

def km_to_miles(km: float) -> float { return km * 0.621371; }
sem km_to_miles = "Convert kilometres to miles.";
def ask(q: str) -> str by llm(tools=[km_to_miles]);  # tools are function references
```

- `sem` is what the model sees. One plain string per `sem`; `sem X = ("a" "b");` does not parse. Docstrings and comments are not sent.
- Return types can be `str`, `int`, `bool`, enums, `obj`s, `list[...]`, and `T | None`.
- Method form: `def advise(q: str) -> str by llm(tools=[self.deposit]);` inside an `obj`; the object's fields are sent as context.
- Multi-turn: `def chat(m: str) -> str by llm(conversation=history, system_prompt="...");` where `history` is a caller-owned list, appended in place.
- A typed answer that cannot be converted raises `OutputConversionError` after retries. Catch that, not `Exception`.
- A `by llm` function has no body; never write both.

MockLLM:
- `outputs` are used in order, one per model call. For a typed return, queue the value itself: `Priority.HIGH`, `Triage(priority=Priority.LOW, summary="x")`.
- A tool call is `MockToolCall(tool=km_to_miles, args={"km": 10.0})`, followed by the final answer.
- Inspect what was sent: `llm.seen` (one entry per call), `llm.sent("tools")`, `llm.exhausted()`.
- Count outputs before running: every model call takes one, a tool loop takes one per step, and a typed answer that fails conversion is retried up to 3 more times (`max_output_retries`), each retry taking another. "MockLLM has no queued output left for call N" means the queue ran short.
- Fill the queue in the `glob` itself, below the types, as above. A `glob` above `obj Triage` fails at run time. Do not fill it in `with entry:__main__ { }`: that runs only when the file is run directly, never when a web app or a test imports it, so the queue stays empty.
- Tests can swap the model: `import main; main.llm = MockLLM(outputs=[...]);` (`import from main { triage }` has no trailing semicolon).

Check with `jac check main.jac`, then `jac run main.jac`.

---


# Jac across files and folders

Check with `jac check .` (every `.jac` under the folder; `jac check main.jac` skips errors inside imported files). Run with `jac run main.jac`, test with `jac test tests/test_x.jac`, all from the project root.

## Layout

- A folder of `.jac` files is a package; no `__init__.jac` needed. `models/book.jac` is `models.book`.
- Demo code in `main.jac` goes in `with entry:__main__ { ... }`; other modules hold declarations only.
- Keep experiments out of the project: `jac check .` checks them too, and a second copy of a package (`scratch/models/book.jac`) gives E1053 "Cannot assign Book to parameter 'book' of type Book". Try behaviour in a test in `tests/` (it stays part of the project) rather than a scratch file you then have to delete.

## Imports

- Write `import from models.book { Book, make_book }` with no `;` after the `}` (`};` is E0030), not `from models.book import Book` (E0005).
- Write `import models.book;` then `models.book.Book(...)` for qualified use.
- No-dot paths start at the project root from every folder, `tests/` included: write `import from shapes.shape { Circle }`, not `import from shape { Circle }` (W1100 Module not found) and not `import from ..shapes.shape { Circle }` (check passes, `jac test` fails "attempted relative import beyond top-level package").
- Inside a package import a sibling as `.item` or `shop.item`, never bare `item`: check and run accept it, but `jac test` of any file importing the package prints `1 skipped` and runs nothing.

## Barrels

`shop/__init__.jac` re-exports, so callers write `import from shop { Item, add }` and get the same objects:

```jac
import from .item { Item }
import from .stock { add, reset }
```

## Module state

- Write `glob counts: dict[str, int] = {};` at module level, not `counts = {};` (E0005, E0030).
- Functions assign globs directly; there is no `global` statement (E0002):

```jac
glob added: int = 0;
def reset { counts.clear(); added = 0; }
```

- Every importer shares one copy of a module's globs.
- Text over several lines needs `"""..."""`; a newline inside `"..."` is E0100.

## Types across files

- An edge in its own file imports its node types and names its endpoints; `edge Track { ... }` is E2086:

```jac
import from graph.stations { Station }

edge Track: Station --> Station { has minutes: int; }
```

- Edge objects between two nodes: `[edge a ->:Track:-> b]`, then read fields (`es[0].minutes`); edges have no `.target`.
- Methods have no `self` parameter (E0052, E2015): `def add(b: Book) { self.books.append(b); }`.

## Declarations and bodies in two files

`shop/item.jac` declares; `shop/item.impl.jac` (same folder, same base name, no import between them) holds the bodies. A declared method with no body anywhere is E2087.

```jac
obj Item { has name: str; has price: float; def total(qty: int) -> float; }
```

```jac
impl Item.total(qty: int) -> float { return self.price * qty; }
```

## Tests in tests/

The test name is a string; `test item_total {` is E0001.

```jac
import from shop.item { Item }

test "item total" { assert Item(name="pen", price=2.0).total(3) == 6.0; }
```

## Other

- Lambdas are braced: `sorted(ws, key=lambda (w: str) { (-counts[w], w); })`; `lambda w: ...` is E0022.
- `jac run` may print `note: ... preferred native but did not lower ... (error[E5092] ...)`. A note: the program ran.

---


# Streaming an answer to the page (jac 0.39)

Real streaming is a backend generator handed to `report`, turning the response into a live
SSE stream the browser gets piece by piece. `return`/`report <str>`, and any client-only
reveal (fade-in words, a JS `setInterval` over finished text), send it all at once and can't
show the start while the rest is still coming. The model call itself isn't token-streamed -
call byLLM once for the full text, then yield it out with a short `time.sleep` between
pieces.

```jac
import time;
import from typing { Generator }
import from jaclang.byllm.lib { Model }

glob reply_llm = Model(model_name="gpt-4o-mini");

def generate_reply(question: str) -> str by reply_llm();

def:pub ask(chat_id: str, question: str) -> None {
    c = find_chat(chat_id);
    if c is None { return; }
    add_message(chat_id, "user", question);   # commit the turn before `report`, see below

    def stream -> Generator[str, None, None] {
        full = generate_reply(question);       # one normal call, full text back
        for w in full.split(" ") {
            time.sleep(0.05);
            yield w + " ";
        }
    }
    report stream();
}
```

- `glob reply_llm = Model(...)` needs `import from jaclang.byllm.lib { Model }` above it.
  Without it, `jac check`/`jac build` still pass (only a warning), but the server crashes at
  startup with "name 'Model' is not defined", and *every* function in that module 500s as
  "Function could not be loaded" - a broken "create chat" or "send" button is often this,
  not a bug in that button's own code. No internet is needed: use
  `Model(model_name="gpt-4o-mini")`, never a hand-rolled `requests.post`.
- A plain `import time;` ends with `;`; `import from mod { Name }` never does. Mixing them
  on one line with no `;` between, or adding a `;` after the closing `}`, both fail to
  parse - put each on its own line, plain imports first.
- **Node/edge writes inside the generator body never commit** - `add_message` (or any
  `++>`/`del`) after a `yield` is silently lost, since the request's commit happens before
  the generator is driven. Save the user's turn *before* `report stream()`; save the
  assistant's reply from the **client**, once it has the full text, with a normal awaited
  call - not from inside `stream`.
- Fetch the stream with `fetch("/function/ask", {"method": "POST", "headers":
  {"Content-Type": "application/json"}, "body": JSON.stringify({"chat_id": id, "question": q})})`
  - the function's own name and parameter names. A GET with the arguments in the URL, or any
  made-up path, 404s silently, so the reply never streams; `await ask(...)` as an RPC stub
  can't be used either - it awaits the whole response instead of reading it piece by piece.
- The SSE body is `data: "word "` per chunk (JSON-encoded), ending with `event: end` then
  `data: {}`. Read with `resp.body.getReader()`/`TextDecoder`, split decoded text on blank
  lines into frames (buffer a partial last frame across reads), and for each `data: ` line
  not inside an `event:` frame do `JSON.parse(line.slice(6))`, not the raw substring.
- Track accumulated text in a `pending`/`streaming` state var next to a busy indicator;
  clear both only once `done` and the message is reloaded. Reset this state when starting or
  switching conversations too, not just on send, or a stuck reply follows into the next one.
- A conversation should already exist and be open on first load - create one while loading
  the page if there are none, rather than leaving "+ New Chat" as the only way in.
