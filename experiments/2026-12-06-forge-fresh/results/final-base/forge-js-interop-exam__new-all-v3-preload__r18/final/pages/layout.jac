import from "@jac/runtime" { Outlet, useLocation, jacIsLoggedIn, jacLogout, useNavigate }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <>
    <style>{"""
        body {
            margin: 0;
            padding: 0;
            font-family: system-ui, -apple-system, sans-serif;
        }
        .shell {
            min-height: 100vh;
            padding: 20px;
            background-color: #fff;
        }
        .shell nav {
            margin-bottom: 30px;
            border-bottom: 1px solid #ddd;
            padding-bottom: 15px;
        }
        .shell-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .shell-header h1 {
            margin: 0;
        }
        .logout-btn {
            padding: 8px 16px;
            background-color: #f0f0f0;
            border: 1px solid #ccc;
            border-radius: 4px;
            cursor: pointer;
        }
    """}</style>
    <div class="shell">
        {loggedIn and <nav>
            <div class="shell-header">
                <h1>📔 My Journal</h1>
                <button class="logout-btn" onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>Log out</button>
            </div>
        </nav>}
        <Outlet/>
    </div>
    </>
}
