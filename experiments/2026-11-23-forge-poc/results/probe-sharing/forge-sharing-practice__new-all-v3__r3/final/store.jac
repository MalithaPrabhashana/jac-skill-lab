node Document {
    has title: str,
        text: str,
        owner_id: str,
        shared_with: str | None = None;
}

def:pub add_document(title: str, text: str) -> Document {
    return root ++> Document(title=title, text=text, owner_id="user");
}

def:pub list_documents -> list[Document] {
    return [root -->][?:Document];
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
            doc.title = title;
            doc.text = text;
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

def:pub share_document(doc_id: str, username: str) -> bool {
    for doc in [root -->][?:Document] {
        if jid(doc) == doc_id {
            doc.shared_with = username;
            return True;
        }
    }
    return False;
}

def:pub get_shared_docs(target_user: str) -> list[Document] {
    return [];
}

walker:pub GetSharedDoc {
    has doc_id: str,
        target_user: str,
        reports: list[Document] = [];

    can start with Root entry {
        visit [-->][?:Document];
    }

    can each with Document entry {
        if jid(here) == self.doc_id and here.shared_with == self.target_user {
            report here;
        }
    }
}
