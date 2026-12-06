import from store { Entry, add_entry, list_entries, delete_entry }
import from "@jac/runtime" {
    jacSignup, jacLogin, jacLogout, jacIsLoggedIn, SignupResult,
    Link, Outlet
}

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

    <div class="auth-container">
        <h1>Personal Journal</h1>
        <div class="auth-form">
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
            <button onClick={lambda { signUp(); }}>Sign up</button>
            <button onClick={lambda { logIn(); }}>Log in</button>
            {error and <p class="error">{error}</p>}
        </div>
    </div>
}

def:pub Journal -> JsxElement {
    has entries: list[Entry] = [],
        draft: str = "",
        error: str = "";

    can with entry {
        load_draft();
        load_entries();
    }

    async def load_entries {
        entries = await list_entries();
    }

    async def save_entry {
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
        clear_draft();
        await load_entries();
    }

    def load_draft {
        saved = localStorage.getItem("journal_draft");
        if saved {
            draft = saved;
        }
    }

    def save_draft_to_storage {
        localStorage.setItem("journal_draft", draft);
    }

    def clear_draft {
        localStorage.removeItem("journal_draft");
    }

    async def delete_entry_by_id(id: str) {
        ok: bool = False;
        ok = await delete_entry(id);
        if ok {
            await load_entries();
        }
    }

    async def logout {
        jacLogout();
        globalThis.location.reload();
    }

    <div class="journal-container">
        <div class="header">
            <h1>My Journal</h1>
            <button onClick={lambda { logout(); }}>Log out</button>
        </div>

        <div class="entry-form">
            <textarea placeholder="Start writing... Your draft is auto-saved" value={draft}
                onChange={lambda (e: ChangeEvent) {
                    draft = e.target.value;
                    save_draft_to_storage();
                }}/>
            <button onClick={lambda { save_entry(); }}>Save Entry</button>
            {error and <p class="error">{error}</p>}
        </div>

        <div class="entries-list">
            <h2>Past Entries</h2>
            {len(entries) > 0 and <ul>
                {[
                    <li key={jid(e)} class="entry-item">
                        <div class="entry-text">{e.text}</div>
                        <div class="entry-meta">
                            <span class="entry-date">{format_date(e.created_at)}</span>
                            <button onClick={lambda { delete_entry_by_id(jid(e)); }} class="delete-btn">Delete</button>
                        </div>
                    </li>
                    for e in entries
                ]}
            </ul>}
            {len(entries) == 0 and <p class="empty-state">No entries yet. Start writing!</p>}
        </div>
    </div>
}

def format_date(timestamp: int) -> str {
    date_obj = globalThis.Date(timestamp * 1000);
    return str(date_obj.toLocaleString());
}

def:pub app(children: any) -> JsxElement {
    has loggedIn: bool = jacIsLoggedIn();

    async def handle_login_done {
        loggedIn = True;
    }

    <div>
        {loggedIn and <Journal/>}
        {not loggedIn and <Login onDone={lambda { handle_login_done(); }}/>}
    </div>
}
