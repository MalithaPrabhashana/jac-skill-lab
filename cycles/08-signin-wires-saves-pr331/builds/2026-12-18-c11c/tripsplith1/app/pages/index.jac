"""The home page: the reminders to dismiss, the trips the signed-in person is in, and forms to start a trip or join one.

A reminder stays here until its person dismisses it."""

import from "@jac/runtime" { Link, navigate, RemoteError }

def:pub page -> JsxPage;
