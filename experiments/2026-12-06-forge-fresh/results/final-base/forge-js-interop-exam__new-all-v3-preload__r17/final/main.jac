import from "@jac/runtime" { ChangeEvent, FormEvent, jacSignup, jacLogin }
import from store { Entry, add_entry, delete_entry, ListEntries }

def:pub app -> JsxElement {
    has loggedIn: bool = False,
        username: str = "",
        password: str = "",
        entries: list[Entry] = [],
        text: str = "",
        error: str = "";

    async def load {
        res = root spawn ListEntries();
        entries = res.reports;
    }

    can with entry {
        loggedIn = False;
    }

    async def signUp {
        ok: bool = False;
        ok = await jacSignup(username, password);
        if ok {
            ok = await jacLogin(username, password);
        }
        if ok {
            loggedIn = True;
            await load();
        } else {
            error = "Sign up failed";
        }
    }

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if ok {
            loggedIn = True;
            await load();
        } else {
            error = "Login failed";
        }
    }

    async def addEntry(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Entry cannot be empty";
            return;
        }
        made: Entry | None = None;
        made = await add_entry(text);
        if made is None {
            error = "Failed to add entry";
            return;
        }
        error = "";
        text = "";
        await load();
    }

    async def remove(id: str) {
        ok: bool = False;
        ok = await delete_entry(id);
        if not ok {
            error = "Failed to delete entry";
            return;
        }
        await load();
    }

    if not loggedIn {
        return <div>
            <h1>Journal Login</h1>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
            <br/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
            <br/>
            <button onClick={lambda { signUp(); }}>Sign up</button>
            <button onClick={lambda { logIn(); }}>Log in</button>
            {error and <p><strong>{error}</strong></p>}
        </div>;
    }

    return <div>
        <h1>My Journal</h1>
        <button onClick={lambda { loggedIn = False; }}>Log out</button>
        <hr/>

        <form onSubmit={addEntry}>
            <textarea placeholder="Start writing..." value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                rows={6} cols={60}/>
            <br/>
            <button type="submit">Save Entry</button>
            {error and <p><strong>{error}</strong></p>}
        </form>

        <hr/>

        <h2>Entries</h2>
        <ul>
            {[
                <li key={jid(e)}>
                    <p><strong>{e.created_at}</strong></p>
                    <p>{e.text}</p>
                    <button onClick={lambda { remove(jid(e)); }}>Delete</button>
                    <hr/>
                </li>
                for e in reversed(entries)
            ]}
        </ul>
    </div>;
}
