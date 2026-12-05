node UserProfile {
    has username: str = "";
}

node Document {
    has title: str = "",
        text: str = "",
        owner: str = "",
        shared_with: list[str] = [];
}

def:protect get_current_username -> str {
    profiles = [root -->][?:UserProfile];
    if len(profiles) > 0 {
        return profiles[0].username;
    }
    return "";
}

def:pub get_current_user -> dict[str, any] {
    return {"username": "unknown"};
}

def:protect ensure_user_profile(username: str) -> UserProfile {
    profiles = [root -->][?:UserProfile];
    if len(profiles) > 0 {
        return profiles[0];
    }
    return root ++> UserProfile(username=username);
}

def:protect add_document(title: str, owner: str = "") -> Document {
    if not owner.strip() {
        owner = get_current_username();
    }
    return root ++> Document(title=title.strip(), owner=owner);
}

def:protect get_document(doc_id: str) -> Document | None {
    for doc in [root -->][?:Document] {
        if jid(doc) == doc_id {
            return doc;
        }
    }
    return None;
}

walker:protect ListOwnDocuments {
    has reports: list[dict[str, any]] = [];

    can start with Root entry {
        visit [-->][?:Document];
    }

    can each with Document entry {
        report {"id": jid(here), "title": here.title, "text": here.text};
    }
}

def:protect update_document(doc_id: str, title: str, text: str) -> bool {
    doc = get_document(doc_id);
    if doc is None {
        return False;
    }
    doc.title = title.strip();
    doc.text = text;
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

def:protect share_document(doc_id: str, username: str) -> bool {
    doc = get_document(doc_id);
    if doc is None {
        return False;
    }
    if username not in doc.shared_with {
        doc.shared_with.append(username);
    }
    return True;
}

def:protect unshare_document(doc_id: str, username: str) -> bool {
    doc = get_document(doc_id);
    if doc is None {
        return False;
    }
    if username in doc.shared_with {
        doc.shared_with.remove(username);
    }
    return True;
}

def:pub get_all_shared(username: str) -> list[dict[str, any]] {
    shared: list[dict[str, any]] = [];
    shared_docs = [root -->][?:Document];
    for doc in shared_docs {
        if username in doc.shared_with {
            shared.append({"id": jid(doc), "title": doc.title, "text": doc.text, "owner": doc.owner});
        }
    }
    return shared;
}
