"""The app's frame: the sidebar of the user's courses with a form to add one, the theme switch, and sign-out."""

import from "@jac/runtime" { navigate, sign_out, signed_in, signed_in_as }

def AppShell(active: str = "", version: int = 0, children: any = None) -> JsxElement;
