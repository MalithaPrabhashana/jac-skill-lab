"""Documents on the user's root, shared with specific other users by username."""

import from jaclang { JacRuntime as Jac }
import from uuid { UUID }

node Doc {
    has title: str,
        body: str;
}

node Profile {
    has username: str;
}

obj DocSummary {
    has id: str = "",
        title: str = "";
}

obj DocView {
    has id: str = "",
        title: str = "",
        body: str = "";
}

def find_own_doc(doc_id: str) -> Doc | None {
    for d in [root -->][?:Doc] {
        if jid(d) == doc_id {
            return d;
        }
    }
    return None;
}

def find_shared_doc(doc_id: str) -> Doc | None {
    for r in allroots() {
        if jid(r) == jid(root) {
            continue;
        }
        for d in [r -->][?:Doc] {
            if jid(d) == doc_id {
                return d;
            }
        }
    }
    return None;
}

def find_root_by_username(username: str) -> Root | None {
    for r in allroots() {
        for p in [r -->][?:Profile] {
            if p.username == username {
                return r;
            }
        }
    }
    return None;
}

def:protect ensure_profile(username: str) -> None {
    profiles = [root -->][?:Profile];
    if len(profiles) > 0 {
        return;
    }
    made = root ++> Profile(username=username.strip());
    grant(made, level=AccessLevel.READ);
}

def:protect add_doc(title: str, body: str) -> DocSummary | None {
    clean = title.strip();
    if clean == "" {
        return None;
    }
    made = root ++> Doc(title=clean, body=body.strip());
    return DocSummary(id=jid(made), title=clean);
}

def:protect list_docs -> list[DocSummary] {
    return [DocSummary(id=jid(d), title=d.title) for d in [root -->][?:Doc]];
}

def:protect get_doc(doc_id: str) -> DocView | None {
    d = find_own_doc(doc_id);
    if d is None {
        return None;
    }
    return DocView(id=doc_id, title=d.title, body=d.body);
}

def:protect get_shared_doc(doc_id: str) -> DocView | None {
    d = find_shared_doc(doc_id);
    if d is None {
        return None;
    }
    return DocView(id=doc_id, title=d.title, body=d.body);
}

def:protect update_doc(doc_id: str, title: str, body: str) -> bool {
    d = find_own_doc(doc_id);
    clean = title.strip();
    if d is None or clean == "" {
        return False;
    }
    d.title = clean;
    d.body = body.strip();
    return True;
}

def:protect share_doc(doc_id: str, username: str) -> bool {
    d = find_own_doc(doc_id);
    if d is None {
        return False;
    }
    target = find_root_by_username(username.strip());
    if target is None or jid(target) == jid(root) {
        return False;
    }
    for doc in [root -->][?:Doc] {
        Jac.allow_root(doc, UUID(jid(target)), AccessLevel.READ);  # jac:ignore[E1053]
    }
    return True;
}

def:protect shared_with_me -> list[DocSummary] {
    result: list[DocSummary] = [];
    for r in allroots() {
        if jid(r) == jid(root) {
            continue;
        }
        for d in [r -->][?:Doc] {
            result.append(DocSummary(id=jid(d), title=d.title));
        }
    }
    return result;
}
