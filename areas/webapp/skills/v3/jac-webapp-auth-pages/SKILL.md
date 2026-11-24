---
name: jac-webapp-auth-pages
description: Load with jac-webapp before adding sign-up, log-in and log-out, per-user data, protected pages, or several pages with links, route parameters and navigation to a Jac web app.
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
