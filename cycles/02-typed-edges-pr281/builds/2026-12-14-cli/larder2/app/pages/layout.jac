"""The layout around every page: the top bar and its links, the theme switch, and the guard that sends strangers away."""

import from "@jac/runtime" { Link, Outlet, navigate, useLocation, signed_in_name, sign_out }

glob LINKS: list[list[str]] = [
    ["/", "Home"],
    ["/ingredients", "Larder"],
    ["/recipes", "Recipes"],
    ["/paste", "Paste a recipe"],
    ["/plan", "Week plan"],
    ["/shopping", "Shopping list"],
];

def:pub layout -> JsxLayout;
