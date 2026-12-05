import from jaclang { JacRuntime as Jac }
import from uuid { UUID }

node Profile { has username: str; }

node Document {
    has title: str;
    has content: str;
}

def:protect ensure_profile(username: str) -> None {
    if len([root -->][?:Profile]) > 0 { return; }
    made = root ++> Profile(username=username.strip());
    grant(made, level=AccessLevel.READ);  # jac:ignore[E1053]
}

def:protect add_document(title: str, content: str) -> Document {
    return root ++> Document(title=title.strip(), content=content);
}

def:protect list_documents -> list[Document] {
    return [root -->][?:Document];
}

def:protect get_document(doc_id: str) -> Document | None {
    for doc in [root -->][?:Document] {
        if jid(doc) == doc_id { return doc; }
    }
    return None;
}

def:protect update_document(doc_id: str, title: str, content: str) -> bool {
    doc = get_document(doc_id);
    if doc is None { return False; }
    doc.title = title.strip();
    doc.content = content;
    return True;
}

def:protect delete_document(doc_id: str) -> bool {
    for doc in [root -->][?:Document] {
        if jid(doc) == doc_id {
            del doc;
            return True;
        }
    }
    return False;
}

def:pub find_root_by_username(username: str) -> Root | None {
    for r in allroots() {
        for p in [r -->][?:Profile] {
            if p.username.lower() == username.lower() {
                return r;
            }
        }
    }
    return None;
}

def:protect share_document(doc_id: str, username: str) -> bool {
    doc = get_document(doc_id);
    if doc is None { return False; }
    target_root = find_root_by_username(username.strip());
    if target_root is None { return False; }
    if jid(target_root) == jid(root) { return False; }
    Jac.allow_root(doc, UUID(jid(target_root)), AccessLevel.READ);  # jac:ignore[E1053]
    return True;
}

def:protect list_shared_with_me -> list[Document] {
    result: list[Document] = [];
    for r in allroots() {
        if jid(r) == jid(root) { continue; }
        docs = [r -->][?:Document];
        result.extend(docs);
    }
    return result;
}

def:protect unshare_document(doc_id: str, username: str) -> bool {
    doc = get_document(doc_id);
    if doc is None { return False; }
    target_root = find_root_by_username(username.strip());
    if target_root is None { return False; }
    Jac.disallow_root(doc, UUID(jid(target_root)));
    return True;
}
