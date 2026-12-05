import from jaclang { JacRuntime as Jac }
import from uuid { UUID }

node Profile {
    has username: str;
}

node Doc {
    has title: str;
    has text: str;
}

obj DocInfo {
    has id: str;
    has title: str;
    has text: str;
    has is_owner: bool = True;
}

def:protect ensure_profile {
    for p in [root -->][?:Profile] {
        return;
    }
    p = root ++> Profile(username="");
    Jac.allow_root(p, UUID(jid(root)), 1); # jac:ignore[E1053]
}

def:protect set_username(username: str) -> bool {
    for p in [root -->][?:Profile] {
        p.username = username;
        return True;
    }
    return False;
}

def:protect add_doc(title: str) -> DocInfo | None {
    if not title.strip() { return None; }
    d = root ++> Doc(title=title.strip(), text="");
    return DocInfo(id=jid(d), title=d.title, text=d.text, is_owner=True);
}

def:protect list_docs -> list[DocInfo] {
    result: list[DocInfo] = [];
    for d in [root -->][?:Doc] {
        result.append(DocInfo(id=jid(d), title=d.title, text=d.text, is_owner=True));
    }
    return result;
}

def:protect get_doc(doc_id: str) -> DocInfo | None {
    for d in [root -->][?:Doc] {
        if jid(d) == doc_id {
            return DocInfo(id=jid(d), title=d.title, text=d.text, is_owner=True);
        }
    }
    return None;
}

def:protect update_doc(doc_id: str, title: str, text: str) -> bool {
    for d in [root -->][?:Doc] {
        if jid(d) == doc_id {
            d.title = title;
            d.text = text;
            return True;
        }
    }
    return False;
}

def:protect delete_doc(doc_id: str) -> bool {
    for d in [root -->][?:Doc] {
        if jid(d) == doc_id {
            del d;
            return True;
        }
    }
    return False;
}

def find_root_by_username(username: str) -> Root | None {
    for r in allroots() {
        for p in [r -->][?:Profile] {
            if p.username == username { return r; }
        }
    }
    return None;
}

def:protect share_doc(doc_id: str, username: str) -> bool {
    d: Doc | None = None;
    for doc in [root -->][?:Doc] {
        if jid(doc) == doc_id {
            d = doc;
            break;
        }
    }
    if d is None { return False; }

    target = find_root_by_username(username.strip());
    if target is None { return False; }

    Jac.allow_root(d, UUID(jid(target)), 1); # jac:ignore[E1053]
    return True;
}

def:pub shared_with_me -> list[DocInfo] {
    result: list[DocInfo] = [];
    for r in allroots() {
        if jid(r) == jid(root) { continue; }
        for d in [r -->][?:Doc] {
            result.append(DocInfo(id=jid(d), title=d.title, text=d.text, is_owner=False));
        }
    }
    return result;
}

def:pub get_shared_doc(doc_id: str) -> DocInfo | None {
    for r in allroots() {
        if jid(r) == jid(root) { continue; }
        for d in [r -->][?:Doc] {
            if jid(d) == doc_id {
                return DocInfo(id=jid(d), title=d.title, text=d.text, is_owner=False);
            }
        }
    }
    return None;
}
