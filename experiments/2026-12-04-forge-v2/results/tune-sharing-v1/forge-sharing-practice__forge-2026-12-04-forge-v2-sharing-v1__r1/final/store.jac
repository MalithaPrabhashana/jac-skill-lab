node Document {
    has title: str,
        text: str,
        owner_username: str;
}

node DocumentShare {
    has shared_with_username: str,
        owner_username: str,
        document_id: str,
        document_title: str,
        document_text: str;
}

def:protect create_document(title: str, text: str, owner: str) -> Document {
    return root ++> Document(title=title, text=text, owner_username=owner);
}

def:protect list_documents(owner: str) -> list[Document] {
    return [root -->][?:Document];
}

def:protect get_document(doc_id: str, owner: str) -> Document | None {
    for d in [root -->][?:Document] {
        if jid(d) == doc_id {
            return d;
        }
    }
    return None;
}

def:protect update_document(doc_id: str, title: str, text: str, owner: str) -> bool {
    for d in [root -->][?:Document] {
        if jid(d) == doc_id {
            d.title = title;
            d.text = text;
            return True;
        }
    }
    return False;
}

def:protect delete_document(doc_id: str, owner: str) -> bool {
    for d in [root -->][?:Document] {
        if jid(d) == doc_id {
            del d;
            return True;
        }
    }
    return False;
}

def:pub share_document(doc_id: str, with_username: str, owner: str, doc_title: str, doc_text: str) -> bool {
    if not with_username.strip() {
        return False;
    }
    root ++> DocumentShare(
        shared_with_username=with_username.strip(),
        owner_username=owner,
        document_id=doc_id,
        document_title=doc_title,
        document_text=doc_text
    );
    return True;
}

def:pub unshare_document(doc_id: str, with_username: str, owner: str) -> bool {
    for ds in [root -->][?:DocumentShare] {
        if ds.document_id == doc_id and ds.shared_with_username == with_username and ds.owner_username == owner {
            del ds;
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

walker:pub ListSharedDocuments {
    has username: str,
        reports: list[DocumentShare] = [];

    can start with Root entry { visit [-->][?:DocumentShare]; }

    can each with DocumentShare entry {
        if here.shared_with_username == self.username {
            report here;
        }
    }
}

walker:pub ListSharedWith {
    has doc_id: str,
        owner_username: str,
        reports: list[str] = [];

    can start with Root entry { visit [-->][?:DocumentShare]; }

    can each with DocumentShare entry {
        if here.document_id == self.doc_id and here.owner_username == self.owner_username {
            report here.shared_with_username;
        }
    }
}
