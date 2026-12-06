import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn }
import from store { Entry, add_entry, list_entries, get_draft, save_draft, delete_entry }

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
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div class="auth-container">
        <h1>Personal Journal</h1>
        <div class="auth-form">
            <input
                placeholder="Username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                onKeyPress={lambda (e: KeyboardEvent) {
                    if e.key == "Enter" { logIn(); }
                }}
            />
            <input
                placeholder="Password"
                type="password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                onKeyPress={lambda (e: KeyboardEvent) {
                    if e.key == "Enter" { logIn(); }
                }}
            />
            <div class="auth-buttons">
                <button onClick={lambda { signUp(); }}>Sign Up</button>
                <button onClick={lambda { logIn(); }}>Log In</button>
            </div>
            {error and <p class="error">{error}</p>}
        </div>
    </div>
}

def:pub Journal -> JsxElement {
    has loggedIn: bool = jacIsLoggedIn(),
        entries: list[Entry] = [],
        draft: str = "",
        error: str = "";

    can with entry {
        load();
    }

    async def load {
        entries = await list_entries();
        draft = await get_draft();
    }

    async def save_draft_text {
        await save_draft(draft);
    }

    async def submit_entry {
        if not draft.strip() {
            error = "Entry cannot be empty";
            return;
        }
        made: Entry | None = None;
        made = await add_entry(draft);
        if made is None {
            error = "Failed to save entry";
            return;
        }
        error = "";
        draft = "";
        await save_draft("");
        await load();
    }

    async def remove_entry(id: str) {
        ok: bool = False;
        ok = await delete_entry(id);
        if ok {
            await load();
        }
    }

    async def logout {
        jacLogout();
        loggedIn = False;
    }

    <div class="journal-container">
        <div class="journal-header">
            <h1>Personal Journal</h1>
            <button class="logout-btn" onClick={lambda { logout(); }}>Log Out</button>
        </div>

        <div class="entry-editor">
            <h2>New Entry</h2>
            <textarea
                placeholder="Write your thoughts here... Your draft is saved automatically."
                value={draft}
                onChange={lambda (e: ChangeEvent) {
                    draft = e.target.value;
                    save_draft_text();
                }}
                class="editor"
            ></textarea>
            <div class="editor-actions">
                <button
                    class="submit-btn"
                    onClick={lambda { submit_entry(); }}
                >Save Entry</button>
            </div>
            {error and <p class="error">{error}</p>}
        </div>

        <div class="entries-section">
            <h2>Past Entries</h2>
            {len(entries) == 0 and <p class="empty">No entries yet. Start writing!</p>}
            {len(entries) > 0 and <ul class="entries-list">
                {[
                    <li key={jid(e)} class="entry-item">
                        <div class="entry-content">
                            <p class="entry-date">{e.formatted_date}</p>
                            <p class="entry-text">{e.text}</p>
                        </div>
                        <button
                            class="delete-btn"
                            onClick={lambda { remove_entry(jid(e)); }}
                        >Delete</button>
                    </li>
                    for e in entries
                ]}
            </ul>}
        </div>
    </div>
}

def:pub app -> JsxElement {
    has loggedIn: bool = jacIsLoggedIn();

    <div>
        {loggedIn and <Journal/>}
        {not loggedIn and <Login onDone={lambda { loggedIn = True; }}/>}
    </div>
}
