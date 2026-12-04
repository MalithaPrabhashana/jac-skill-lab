node Document {
    has title: str,
        text: str,
        owner: str;
}

node Share {
    has shared_with: str;
}

def:protect create_document(title: str, text: str, owner: str) -> Document {
    return root ++> Document(title=title, text=text, owner=owner);
}

def:protect list_my_documents(owner: str) -> list[Document] {
    docs: list[Document] = [];
    for doc in [root -->][?:Document] {
        if doc.owner == owner {
            docs.append(doc);
        }
    }
    return docs;
}

def:protect get_document(doc_id: str, current_user: str) -> Document | None {
    for doc in [root -->][?:Document] {
        if jid(doc) == doc_id {
            if doc.owner == current_user {
                return doc;
            }
            shares: list[Share] = [doc -->][?:Share];
            for share in shares {
                if share.shared_with == current_user {
                    return doc;
                }
            }
            return None;
        }
    }
    return None;
}

def:protect update_document(doc_id: str, title: str, text: str, current_user: str) -> bool {
    for doc in [root -->][?:Document] {
        if jid(doc) == doc_id {
            if doc.owner != current_user {
                return False;
            }
            doc.title = title;
            doc.text = text;
            return True;
        }
    }
    return False;
}

def:protect share_document(doc_id: str, shared_with: str, current_user: str) -> bool {
    for doc in [root -->][?:Document] {
        if jid(doc) == doc_id {
            if doc.owner != current_user {
                return False;
            }
            shares: list[Share] = [doc -->][?:Share];
            for share in shares {
                if share.shared_with == shared_with {
                    return False;
                }
            }
            doc ++> Share(shared_with=shared_with);
            return True;
        }
    }
    return False;
}

def:protect get_shared_users(doc_id: str, current_user: str) -> list[str] {
    for doc in [root -->][?:Document] {
        if jid(doc) == doc_id and doc.owner == current_user {
            shares: list[Share] = [doc -->][?:Share];
            users: list[str] = [];
            for share in shares {
                users.append(share.shared_with);
            }
            return users;
        }
    }
    return [];
}

def:protect delete_document(doc_id: str, current_user: str) -> bool {
    for doc in [root -->][?:Document] {
        if jid(doc) == doc_id and doc.owner == current_user {
            del doc;
            return True;
        }
    }
    return False;
}
