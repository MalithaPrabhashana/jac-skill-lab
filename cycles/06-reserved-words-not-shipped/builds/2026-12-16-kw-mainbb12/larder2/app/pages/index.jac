"""The home page: how much is in the caller's larder, and where to go next."""

import from "@jac/runtime" { Link, RemoteError }

def Stat(to: str, label: str, value: str, note: str) -> JsxElement;

def:pub page -> JsxPage;
