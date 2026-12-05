node Document {
    has title: str,
        text: str,
        shared_with: list[str] = [];
}

def:protect add_document(title: str, text: str) -> Document | None {
    if not title.strip() { return None; }
    doc = Document(title=title.strip(), text=text, shared_with=[]);
    root ++> doc;
    return doc;
}

def:protect list_my_documents -> list[Document] {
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
    for doc in [root -->][?:Document] {
        if jid(doc) == doc_id {
            doc.title = title.strip();
            doc.text = text;
            return True;
        }
    }
    return False;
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

def:protect share_document(doc_id: str, target_username: str) -> bool {
    for doc in [root -->][?:Document] {
        if jid(doc) == doc_id {
            if target_username not in doc.shared_with {
                doc.shared_with.append(target_username);
            }
            return True;
        }
    }
    return False;
}

walker:pub ListSharedDocuments {
    has reports: list[Document] = [];
    can start with Root entry {
        visit [-->][?:Document];
    }
    can each with Document entry {
        report here;
    }
}

def:pub list_shared_with_me(username: str) -> list[Document] {
    shared_docs: list[Document] = [];
    all_results = root spawn ListSharedDocuments();
    for doc in all_results.reports {
        if username in doc.shared_with {
            shared_docs.append(doc);
        }
    }
    return shared_docs;
}

def:pub get_shared_document(doc_id: str, username: str) -> Document | None {
    all_results = root spawn ListSharedDocuments();
    for doc in all_results.reports {
        if jid(doc) == doc_id and username in doc.shared_with {
            return doc;
        }
    }
    return None;
}
