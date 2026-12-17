"""The frame of every signed-in page: a bar with Tripsplit, who is signed in and a way out, and the page below it."""

import from "@jac/runtime" { Link, RemoteError, navigate, sign_out, signed_in }

def:pub Shell(children: any) -> JsxElement;
