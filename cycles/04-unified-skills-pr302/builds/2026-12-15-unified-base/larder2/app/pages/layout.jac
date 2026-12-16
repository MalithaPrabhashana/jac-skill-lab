"""The frame around every page: the top bar with its links, the theme switch and who is signed in."""

import from "@jac/runtime" { Link, Outlet, navigate, sign_out, signed_in_as, useLocation }

glob LINKS: list[list[str]] = [
    ["/", "Home"],
    ["/larder", "Larder"],
    ["/recipes", "Recipes"],
    ["/import", "Import with AI"],
    ["/plan", "Week plan"],
];

def is_here(path: str, to: str) -> bool;

def apply_theme(theme: str);

def:pub layout -> JsxLayout;
