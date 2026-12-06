node Document {
    has title: str,
        text: str,
        shared_with: list[str] = [];
}

node SharedDocument {
    has title: str,
        text: str,
        owner: str;
}

def:protect add_document(title: str, text: str) -> Document {
    return root ++> Document(title=title, text=text);
}

def:protect list_documents -> list[Document] {
    return [root -->][?:Document];
}

def:protect get_document(doc_id: str) -> Document | None {
    for doc in [root -->][?:Document] {
        if jid(doc) == doc_id {
            return doc;
        }
    }
    return None;
}

def:protect update_document(doc_id: str, title: str, text: str) -> bool {
    doc = get_document(doc_id);
    if doc is None { return False; }
    doc.title = title;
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

def:protect share_document(doc_id: str, with_username: str) -> bool {
    doc = get_document(doc_id);
    if doc is None { return False; }
    if with_username not in doc.shared_with {
        doc.shared_with.append(with_username);
    }
    return True;
}

def:protect get_shared_document(doc_id: str) -> Document | None {
    return get_document(doc_id);
}

def:protect list_shared_documents_i_own -> list[Document] {
    docs: list[Document] = [];
    for doc in [root -->][?:Document] {
        if len(doc.shared_with) > 0 {
            docs.append(doc);
        }
    }
    return docs;
}
