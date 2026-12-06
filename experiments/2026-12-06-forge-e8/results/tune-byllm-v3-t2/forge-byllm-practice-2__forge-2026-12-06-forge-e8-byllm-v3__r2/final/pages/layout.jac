import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry {
        loggedIn = jacIsLoggedIn();
    }

    <>
        <style>{"""
        body { font-family: system-ui, sans-serif; margin: 0; }
        #app { display: flex; flex-direction: column; min-height: 100vh; }
        header { background-color: #2c3e50; color: white; padding: 1rem; margin-bottom: 2rem; }
        header h1 { margin: 0; }
        header > div { max-width: 800px; margin: 0 auto; display: flex; justify-content: space-between; align-items: center; }
        header button { padding: 0.5rem 1rem; background-color: transparent; color: white; border: 1px solid white; border-radius: 4px; cursor: pointer; }
        main { flex: 1; max-width: 800px; margin: 0 auto; width: 100%; padding: 0 1rem; }
        """}</style>
        <header>
            <div>
                <h1>Guest Message Triage</h1>
                {loggedIn and <button onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }}>Log out</button>}
            </div>
        </header>
        <main>
            <Outlet/>
        </main>
    </>
}
