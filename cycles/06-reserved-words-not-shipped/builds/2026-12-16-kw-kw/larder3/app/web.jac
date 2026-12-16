"""The site's entry: its style sheet, and the colour theme the cook last chose, set before any page shows."""

import "./styles/site.css";

def:pub app(children: any) -> JsxElement;

with entry {
    saved = localStorage.getItem("larder-theme");
    if saved == "dark" or saved == "light" {
        document.documentElement.setAttribute("data-theme", saved);
    }
}
