"""The site's entry: its style sheet, the theme it opens in, and the frame every page is shown in."""

import "./styles/site.css";

def:pub app(children: any) -> JsxElement;

with entry {
    stored: any = localStorage.getItem("larder-theme");
    if stored == "dark" or stored == "light" {
        document.documentElement.setAttribute("data-theme", stored);
    }
}
