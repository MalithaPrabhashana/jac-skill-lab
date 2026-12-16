"""The app's shell: the sidebar of the student's courses, making a course, signing out, and the light or dark theme."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def:pub ThemeToggle -> JsxElement;

def:pub Sidebar(current: str, user: str, refresh: int, onSignOut: any, onPick: any) -> JsxElement;
