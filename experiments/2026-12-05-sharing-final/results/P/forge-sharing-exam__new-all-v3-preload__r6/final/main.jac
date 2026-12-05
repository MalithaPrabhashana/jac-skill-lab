import from store { Recipe, add_recipe, list_my_recipes, get_shared_recipes, get_recipe, share_recipe, unshare_recipe, delete_recipe }
import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();
    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"display": "flex", "flexDirection": "column", "minHeight": "100vh"}}>
        {loggedIn and <nav style={{"padding": "1rem", "backgroundColor": "#f0f0f0", "borderBottom": "1px solid #ddd", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
            <Link to="/" style={{"textDecoration": "none", "color": "#333", "fontWeight": "bold"}}>📖 Recipe Box</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"padding": "0.5rem 1rem", "cursor": "pointer"}}>Log out</button>
        </nav>}
        <div style={{"flex": "1", "padding": "1rem"}}>
            <Outlet/>
        </div>
    </div>
}
