import from jaclang { JacRuntime as Jac }
import from uuid { UUID }

node Profile {
    has username: str;
}

node Document {
    has title: str;
    has text: str;
}

def:protect ensure_profile {
    profiles = [root -->][?:Profile];
    if len(profiles) == 0 {
        p = root ++> Profile(username="");
        Jac.allow_root(p, UUID(jid(root)), "READ"); # jac:ignore[E1053]
    }
}

def:protect set_username(username: str) {
    ensure_profile();
    for p in [root -->][?:Profile] {
        p.username = username.strip();
    }
}

def:protect add_document(title: str, text: str) -> Document | None {
    if not title.strip() { return None; }
    return root ++> Document(title=title.strip(), text=text);
}

def:protect list_documents -> list[Document] {
    return [root -->][?:Document];
}

def:protect get_document(doc_id: str) -> Document | None {
    for d in [root -->][?:Document] {
        if jid(d) == doc_id {
            return d;
        }
    }
    return None;
}

def:protect update_document(doc_id: str, title: str, text: str) -> bool {
    for d in [root -->][?:Document] {
        if jid(d) == doc_id {
            d.title = title.strip();
            d.text = text;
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

def:protect share_document(doc_id: str, username: str) -> bool {
    d = get_document(doc_id);
    if d is None { return False; }
    target = find_root_by_username(username.strip());
    if target is None { return False; }
    Jac.allow_root(d, UUID(jid(target)), "READ"); # jac:ignore[E1053]
    return True;
}

def find_root_by_username(username: str) -> Root | None {
    for r in allroots() {
        for p in [r -->][?:Profile] {
            if p.username == username { return r; }
        }
    }
    return None;
}

walker:protect ListSharedWithMe {
    has reports: list[dict[str, str]] = [];

    can start with Root entry {
        visit [root -->][?:Document];
    }

    can each with Document entry {
        report {"id": jid(here), "title": here.title};
    }
}

def:protect list_shared_with_me -> list[dict[str, str]] {
    result: list[dict[str, str]] = [];
    for r in allroots() {
        if jid(r) == jid(root) { continue; }
        for d in [r -->][?:Document] {
            result.append({"id": jid(d), "title": d.title, "owner_id": jid(r)});
        }
    }
    return result;
}
