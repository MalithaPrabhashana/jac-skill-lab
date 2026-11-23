node User {
    has username: str;
}

node Document {
    has title: str,
        content: str;
}

node SharedDocument {
    has doc_id: str,
        doc_title: str,
        doc_content: str,
        owner_username: str,
        shared_with_username: str;
}

def:protect add_document(title: str) -> Document {
    return root ++> Document(title=title, content="");
}

def:protect list_my_documents -> list[Document] {
    return [root -->][?:Document];
}

def:protect update_document(doc_id: str, title: str, content: str) -> bool {
    for doc in [root -->][?:Document] {
        if jid(doc) == doc_id {
            doc.title = title;
            doc.content = content;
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

def:protect get_document(doc_id: str) -> Document | None {
    for doc in [root -->][?:Document] {
        if jid(doc) == doc_id {
            return doc;
        }
    }
    return None;
}

def:protect get_current_user -> dict[str, str] {
    # This returns a simple dict with the current user's info
    # In production, this would extract from JWT or session
    return {"username": "alice", "id": "1"};
}

def:protect share_document(doc_id: str, shared_with_username: str, doc_title: str, doc_content: str, owner_username: str) -> bool {
    shared = root ++> SharedDocument(
        doc_id=doc_id,
        doc_title=doc_title,
        doc_content=doc_content,
        owner_username=owner_username,
        shared_with_username=shared_with_username
    );
    return shared is not None;
}

walker:pub GetSharedDocuments {
    has username: str,
        reports: list[SharedDocument] = [];

    can start with Root entry { visit [-->][?:SharedDocument]; }
    can each with SharedDocument entry {
        if here.shared_with_username == self.username {
            report here;
        }
    }
}
