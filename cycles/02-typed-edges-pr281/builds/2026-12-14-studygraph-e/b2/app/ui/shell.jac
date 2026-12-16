"""The app's frame: the sign-in gate, the header with theme and log out, and the sidebar listing the student's courses."""

import from "@jac/runtime" { Link, navigate, sign_out, signed_in_as }

def mastery_tone(m: float, concepts: int) -> str;

def:pub Shell(active: str, version: int, children: any) -> JsxElement;
