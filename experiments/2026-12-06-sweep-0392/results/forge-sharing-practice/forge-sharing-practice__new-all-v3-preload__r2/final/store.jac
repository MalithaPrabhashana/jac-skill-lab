node Document {
    has title: str;
    has text: str;
}

glob doc_shares: dict[str, dict[str, any]] = {};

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
    doc: Document | None = None;
    doc = get_document(doc_id);
    if doc is not None {
        doc.title = title;
        doc.text = text;
        return True;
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

def:protect share_document(owner_username: str, doc_id: str, title: str, text: str, shared_with_username: str) -> bool {
    if doc_id not in doc_shares {
        doc_shares[doc_id] = {
            "title": title,
            "text": text,
            "owner": owner_username,
            "shared_with": []
        };
    }
    if shared_with_username not in doc_shares[doc_id]["shared_with"] {
        doc_shares[doc_id]["shared_with"].append(shared_with_username);
    }
    return True;
}

def:protect list_shared_with_me(my_username: str) -> list[dict[str, any]] {
    result: list[dict[str, any]] = [];
    for doc_id in doc_shares.keys() {
        doc_info = doc_shares[doc_id];
        if my_username in doc_info["shared_with"] {
            result.append({
                "id": doc_id,
                "title": doc_info["title"],
                "text": doc_info["text"],
                "owner": doc_info["owner"]
            });
        }
    }
    return result;
}

def:protect get_shared_document(doc_id: str) -> dict[str, any] | None {
    if doc_id in doc_shares {
        return doc_shares[doc_id];
    }
    return None;
}
