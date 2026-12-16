"""The frame around every page: Larder's bar with its sections, the theme switch, logging out, and the sign-in gate."""

import from "@jac/runtime" { Link, Outlet, navigate, sign_out, signed_in_name, useLocation }

glob SECTIONS: list[list[str]] = [
    ["/", "Larder", "/"],
    ["/recipes", "Recipes", "/recipe"],
    ["/import", "Paste a recipe", "/import"],
    ["/plan", "Week plan", "/plan"],
    ["/shopping", "Shopping list", "/shopping"],
];

def:pub layout -> JsxLayout;
