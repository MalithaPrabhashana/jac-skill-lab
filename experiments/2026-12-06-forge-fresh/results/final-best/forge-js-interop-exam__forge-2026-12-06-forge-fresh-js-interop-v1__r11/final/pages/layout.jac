import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div>
        <style>{"""
* { margin: 0; padding: 0; box-sizing: border-box; }
body { font-family: system-ui, -apple-system, sans-serif; background-color: #f5f5f5; color: #333; }
.header { background-color: white; border-bottom: 1px solid #ddd; padding: 15px 0; margin-bottom: 20px; box-shadow: 0 1px 3px rgba(0,0,0,0.1); }
.header-content { max-width: 600px; margin: 0 auto; padding: 0 20px; display: flex; justify-content: space-between; align-items: center; }
.title { font-size: 18px; font-weight: bold; text-decoration: none; color: #333; }
.logout-btn { padding: 8px 16px; background-color: #f0f0f0; border: 1px solid #ccc; border-radius: 4px; cursor: pointer; font-size: 14px; }
.logout-btn:hover { background-color: #e0e0e0; }
.logout-btn:disabled { opacity: 0.6; cursor: not-allowed; }
#root > div { max-width: 600px; margin: 0 auto; padding: 20px; }
.login-container { max-width: 400px; margin: 50px auto; text-align: center; }
.login-container h1 { margin-bottom: 30px; font-size: 32px; }
.login-form { background-color: white; padding: 30px; border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
.input-field { display: block; width: 100%; padding: 12px; margin-bottom: 12px; border: 1px solid #ddd; border-radius: 4px; font-size: 14px; font-family: inherit; }
.input-field:focus { outline: none; border-color: #007bff; box-shadow: 0 0 5px rgba(0, 123, 255, 0.3); }
.button-group { display: flex; gap: 10px; margin-top: 20px; }
.btn { flex: 1; padding: 12px; border: none; border-radius: 4px; font-size: 14px; font-weight: 500; cursor: pointer; }
.btn-primary { background-color: #007bff; color: white; }
.btn-primary:hover:not(:disabled) { background-color: #0056b3; }
.btn-success { background-color: #28a745; color: white; }
.btn-success:hover:not(:disabled) { background-color: #1e7e34; }
.btn-delete { background-color: #dc3545; color: white; padding: 6px 12px; font-size: 12px; }
.btn-delete:hover:not(:disabled) { background-color: #c82333; }
.btn:disabled { opacity: 0.6; cursor: not-allowed; }
.error { color: #dc3545; margin-top: 15px; font-size: 14px; }
.journal-container { padding: 0; }
.new-entry { background-color: white; padding: 20px; border-radius: 8px; margin-bottom: 20px; box-shadow: 0 1px 3px rgba(0,0,0,0.1); }
.new-entry h2 { margin-bottom: 15px; font-size: 20px; }
.entry-textarea { display: block; width: 100%; min-height: 120px; padding: 12px; border: 1px solid #ddd; border-radius: 4px; font-family: inherit; font-size: 14px; margin-bottom: 12px; resize: vertical; }
.entry-textarea:focus { outline: none; border-color: #007bff; box-shadow: 0 0 5px rgba(0, 123, 255, 0.3); }
.entries-list { background-color: white; padding: 20px; border-radius: 8px; box-shadow: 0 1px 3px rgba(0,0,0,0.1); }
.entries-list h2 { margin-bottom: 15px; font-size: 20px; }
.entries-ul { list-style: none; }
.entry-item { background-color: #f0f8ff; padding: 15px; margin-bottom: 10px; border-radius: 8px; border: 1px solid #ddd; }
.entry-item:hover { box-shadow: 0 2px 8px rgba(0,0,0,0.1); }
.entry-text { margin: 0 0 10px 0; white-space: pre-wrap; word-break: break-word; line-height: 1.5; }
.no-entries { color: #999; font-style: italic; text-align: center; padding: 20px; }
        """}</style>
        {loggedIn and <nav className="header">
            <div className="header-content">
                <Link to="/" className="title">📔 Journal</Link>
                <button onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }} className="logout-btn">
                    Log out
                </button>
            </div>
        </nav>}
        <Outlet/>
    </div>
}
