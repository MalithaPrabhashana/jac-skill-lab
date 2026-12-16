"""The journal's home: every entry, newest first, filtered by a tag that the address keeps."""

import from js { JsNull }
import from "@jac/runtime" { Link, RemoteError }

def tag_in_address -> str;

def keep_tag_in_address(tag: str);

def:pub page -> JsxPage;
