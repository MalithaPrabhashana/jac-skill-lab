"""Shared navigation bar, present on every page."""

import from 'react-router-dom' { Link }

def:pub NavBar -> JsxElement {
    <nav
        style={{
            "display": "flex",
            "gap": "1.5rem",
            "padding": "1rem",
            "borderBottom": "1px solid #ddd",
            "marginBottom": "1.5rem",
            "fontFamily": "system-ui, -apple-system, sans-serif"
        }}
    >
        <Link to="/">Recipes</Link>
        <Link to="/new">New recipe</Link>
    </nav>
}
