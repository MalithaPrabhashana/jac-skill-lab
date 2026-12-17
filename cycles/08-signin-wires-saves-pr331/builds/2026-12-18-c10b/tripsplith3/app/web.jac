"""The site's entry: its style sheet, the bar with who is signed in, and the sign-in form that every page waits behind."""

import "./styles/site.css";
import from "@jac/runtime" { signed_in_as, sign_out }

def:pub app(children: any) -> JsxElement;
