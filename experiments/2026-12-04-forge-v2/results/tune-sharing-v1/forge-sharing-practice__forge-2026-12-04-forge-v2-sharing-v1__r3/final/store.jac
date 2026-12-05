node Document {
    has title: str,
        text: str;
}

node SharedWith {
    has username: str;
}

def:protect create_document(title: str, text: str) -> Document {
    return root ++> Document(title=title, text=text);
}

def:protect update_document(doc_id: str, title: str, text: str) -> bool {
    for doc in [root -->][?:Document] {
        if jid(doc) == doc_id {
            doc.title = title;
            doc.text = text;
            return True;
        }
    }
    return False;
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
    for doc in [root -->][?:Document] {
        if jid(doc) == doc_id {
            doc ++> SharedWith(username=username);
            return True;
        }
    }
    return False;
}

walker:protect ListDocuments {
    has reports: list[Document] = [];

    can start with Root entry { visit [-->][?:Document]; }
    can each with Document entry { report here; }
}
