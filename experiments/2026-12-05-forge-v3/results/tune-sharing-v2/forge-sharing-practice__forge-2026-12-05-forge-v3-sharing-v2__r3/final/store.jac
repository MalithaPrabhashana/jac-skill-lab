import from jaclang { JacRuntime as Jac }
import from uuid { UUID }

node Profile { has username: str; }
node Document { has title: str; has text: str; }

def:protect ensure_profile(username: str) -> None {
    if len([root -->][?:Profile]) > 0 { return; }
    made = root ++> Profile(username=username.strip());
    grant(made, level=AccessLevel.READ);
}

def:protect add_document(title: str, text: str) -> Document {
    return root ++> Document(title=title.strip(), text=text);
}

def:protect list_documents -> list[Document] {
    return [root -->][?:Document];
}

def:protect get_document(doc_id: str) -> Document | None {
    for d in [root -->][?:Document] {
        if jid(d) == doc_id { return d; }
    }
    return None;
}

def:protect update_document(doc_id: str, title: str, text: str) -> bool {
    d = get_document(doc_id);
    if d is None { return False; }
    d.title = title.strip();
    d.text = text;
    return True;
}

def:protect delete_document(doc_id: str) -> bool {
    for d in [root -->][?:Document] {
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

def:protect share_document(doc_id: str, username: str) -> bool {
    d = get_document(doc_id);
    if d is None { return False; }
    target = find_root_by_username(username.strip());
    if target is None { return False; }
    if jid(target) == jid(root) { return False; }
    Jac.allow_root(d, UUID(jid(target)), AccessLevel.READ); # jac:ignore[E1053]
    return True;
}

def:protect list_shared_documents -> list[Document] {
    result: list[Document] = [];
    for r in allroots() {
        if jid(r) == jid(root) { continue; }
        for d in [r -->][?:Document] {
            result.append(d);
        }
    }
    return result;
}
