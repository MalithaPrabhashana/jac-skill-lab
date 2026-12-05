import from jaclang { JacRuntime as Jac }
import from uuid { UUID }

node Profile {
    has username: str;
}

node Document {
    has title: str;
    has content: str;
}

def:protect ensure_profile {
    profiles = [root -->][?:Profile];
    if len(profiles) == 0 {
        root ++> Profile(username="");
    }
}

def:protect set_username(username: str) -> bool {
    ensure_profile();
    profiles = [root -->][?:Profile];
    if len(profiles) > 0 {
        profiles[0].username = username.strip();
        Jac.allow_root(profiles[0], UUID(jid(root)), "READ");  # jac:ignore[E1053]
        return True;
    }
    return False;
}

def:protect get_username -> str {
    ensure_profile();
    profiles = [root -->][?:Profile];
    if len(profiles) > 0 {
        return profiles[0].username;
    }
    return "";
}

def:protect add_document(title: str, content: str = "") -> Document | None {
    if not title.strip() { return None; }
    return root ++> Document(title=title.strip(), content=content);
}

def:protect get_document(doc_id: str) -> Document | None {
    for d in [root -->][?:Document] {
        if jid(d) == doc_id {
            return d;
        }
    }
    return None;
}

def:protect list_documents -> list[Document] {
    return [root -->][?:Document];
}

def:protect update_document(doc_id: str, title: str, content: str) -> bool {
    for d in [root -->][?:Document] {
        if jid(d) == doc_id {
            d.title = title.strip();
            d.content = content;
            return True;
        }
    }
    return False;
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

def:protect share_document(doc_id: str, target_username: str) -> bool {
    d = get_document(doc_id);
    if d is None { return False; }
    target_root = find_root_by_username(target_username.strip());
    if target_root is None { return False; }
    Jac.allow_root(d, UUID(jid(target_root)), "READ");  # jac:ignore[E1053]
    return True;
}

def:pub find_root_by_username(username: str) -> Root | None {
    for r in allroots() {
        for p in [r -->][?:Profile] {
            if p.username == username { return r; }
        }
    }
    return None;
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
