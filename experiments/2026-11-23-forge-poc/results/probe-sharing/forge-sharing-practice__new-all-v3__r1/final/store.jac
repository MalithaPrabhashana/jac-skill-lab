node User {
    has username: str,
        password_hash: str;
}

node Document {
    has title: str,
        text: str,
        created_at: str,
        updated_at: str;
}

node SharedWith {
    has shared_at: str;
}

def:pub get_user(username: str) -> User | None {
    for u in [root -->][?:User] {
        if u.username == username {
            return u;
        }
    }
    return None;
}

def:pub simple_hash(s: str) -> str {
    h = 0;
    for c in s {
        h = (h * 31 + ord(c)) % 1000000007;
    }
    return str(h);
}

def:pub create_user(username: str, password: str) -> User | None {
    if get_user(username) {
        return None;
    }
    hash_val = simple_hash(password);
    u = User(username=username, password_hash=hash_val);
    root ++> u;
    return u;
}

def:pub verify_password(user: User, password: str) -> bool {
    hash_val = simple_hash(password);
    return user.password_hash == hash_val;
}

def:pub list_user_documents(user: User) -> list[Document] {
    docs = [];
    for edge in [user -->][?:Document] {
        docs.append(edge);
    }
    return docs;
}

def:pub get_document(doc_id: str) -> Document | None {
    for u in [root -->][?:User] {
        for d in [u -->][?:Document] {
            if jid(d) == doc_id {
                return d;
            }
        }
    }
    return None;
}

def:pub create_document(user: User, title: str, text: str = "") -> Document | None {
    if not title.strip() {
        return None;
    }
    now = "2026-11-23T00:00:00";
    doc = Document(title=title.strip(), text=text, created_at=now, updated_at=now);
    user ++> doc;
    return doc;
}

def:pub update_document(doc: Document, title: str = "", text: str = "") -> bool {
    if title { doc.title = title.strip(); }
    if text { doc.text = text; }
    doc.updated_at = "2026-11-23T00:00:00";
    return True;
}

def:pub delete_document(doc_id: str, user: User) -> bool {
    for d in [user -->][?:Document] {
        if jid(d) == doc_id {
            del d;
            return True;
        }
    }
    return False;
}

def:pub share_document(doc: Document, with_user: User) -> bool {
    for edge in [doc -->][?:User] {
        if edge == with_user {
            return False;
        }
    }
    doc ++> SharedWith(shared_at="2026-11-23T00:00:00") ++> with_user;
    return True;
}

def:pub list_shared_with_me(user: User) -> list[tuple[Document, User]] {
    result = [];
    for doc in [root -->][?:Document] {
        for shared_edge in [doc -->][?:SharedWith] {
            for u in [shared_edge -->][?:User] {
                if u == user {
                    owner_list = [doc <--][?:User];
                    if owner_list {
                        result.append((doc, owner_list[0]));
                    }
                }
            }
        }
    }
    return result;
}

def:pub can_access_document(user: User, doc: Document) -> bool {
    for d in [user -->][?:Document] {
        if d == doc {
            return True;
        }
    }
    for shared_edge in [doc -->][?:SharedWith] {
        for u in [shared_edge -->][?:User] {
            if u == user {
                return True;
            }
        }
    }
    return False;
}

def:pub get_document_owner(doc: Document) -> User | None {
    for u in [root -->][?:User] {
        for d in [u -->][?:Document] {
            if d == doc {
                return u;
            }
        }
    }
    return None;
}
