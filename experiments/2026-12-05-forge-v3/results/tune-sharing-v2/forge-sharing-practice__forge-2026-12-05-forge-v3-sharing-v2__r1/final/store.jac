import from jaclang { JacRuntime as Jac }
import from uuid { UUID }

node Profile {
    has username: str;
}

node Document {
    has title: str,
        text: str;
}

def:protect ensure_profile(username: str) -> None {
    if len([root -->][?:Profile]) > 0 { return; }
    made = root ++> Profile(username=username.strip());
    grant(made, level=AccessLevel.READ);
}

def:protect add_document(title: str, text: str) -> Document | None {
    if not title.strip() { return None; }
    return root ++> Document(title=title.strip(), text=text.strip());
}

def:protect list_documents -> list[Document] {
    return [root -->][?:Document];
}

def:protect get_document(id: str) -> Document | None {
    for d in [root -->][?:Document] {
        if jid(d) == id { return d; }
    }
    return None;
}

def:protect update_document(id: str, title: str, text: str) -> bool {
    for d in [root -->][?:Document] {
        if jid(d) == id {
            d.title = title.strip();
            d.text = text.strip();
            return True;
        }
    }
    return False;
}

def:protect delete_document(id: str) -> bool {
    for d in [root -->][?:Document] {
        if jid(d) == id {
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
    Jac.allow_root(d, UUID(jid(target)), AccessLevel.READ);  # jac:ignore[E1053]
    return True;
}

def:protect get_shared_documents -> list[dict[str, str]] {
    result: list[dict[str, str]] = [];
    for r in allroots() {
        if jid(r) == jid(root) { continue; }
        for profile in [r -->][?:Profile] {
            for d in [r -->][?:Document] {
                result.append({
                    "id": jid(d),
                    "title": d.title,
                    "owner": profile.username
                });
            }
        }
    }
    return result;
}
