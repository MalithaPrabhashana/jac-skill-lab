node Document {
    has title: str;
    has text: str;
    has owner_username: str;
}

node SharedDocument {
    has owner_username: str;
    has doc_id: str;
    has title: str;
    has recipient_username: str;
}

def:pub add_document(owner: str, title: str, text: str) -> Document | None {
    if not title.strip() { return None; }
    return root ++> Document(title=title.strip(), text=text.strip(), owner_username=owner);
}

def:pub list_documents(owner: str) -> list[Document] {
    result: list[Document] = [];
    for doc in [root -->][?:Document] {
        if doc.owner_username == owner {
            result.append(doc);
        }
    }
    return result;
}

def:pub get_document(doc_id: str) -> Document | None {
    for doc in [root -->][?:Document] {
        if jid(doc) == doc_id {
            return doc;
        }
    }
    return None;
}

def:pub update_document(doc_id: str, title: str, text: str) -> bool {
    for doc in [root -->][?:Document] {
        if jid(doc) == doc_id {
            doc.title = title.strip();
            doc.text = text.strip();
            return True;
        }
    }
    return False;
}

def:pub delete_document(doc_id: str) -> bool {
    for doc in [root -->][?:Document] {
        if jid(doc) == doc_id {
            del doc;
            return True;
        }
    }
    return False;
}

def:pub list_shared_with_me(username: str) -> list[SharedDocument] {
    result: list[SharedDocument] = [];
    for shared_doc in [root -->][?:SharedDocument] {
        if shared_doc.recipient_username == username {
            result.append(shared_doc);
        }
    }
    return result;
}

def:pub get_shared_document(doc_id: str, username: str) -> Document | None {
    shared_doc_found: bool = False;
    for shared_doc in [root -->][?:SharedDocument] {
        if shared_doc.doc_id == doc_id and shared_doc.recipient_username == username {
            shared_doc_found = True;
            break;
        }
    }
    if shared_doc_found {
        return get_document(doc_id);
    }
    return None;
}

def:pub share_document(owner: str, doc_id: str, recipient_username: str) -> bool {
    for doc in [root -->][?:Document] {
        if jid(doc) == doc_id and doc.owner_username == owner {
            root ++> SharedDocument(
                owner_username=owner,
                doc_id=doc_id,
                title=doc.title,
                recipient_username=recipient_username
            );
            return True;
        }
    }
    return False;
}
