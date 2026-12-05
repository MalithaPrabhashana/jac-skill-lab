node Document {
    has id: str;
    has title: str;
    has text: str;
    has shared_with: list[str] = [];
}

walker ListDocuments {
    has docs: list[dict[str, any]] = [];

    can start with Root entry {
        visit [here -->][?:Document];
    }

    can each with Document entry {
        self.docs.append({
            "id": here.id,
            "title": here.title,
            "shared_with": here.shared_with
        });
    }
}

def:protect list_documents() -> list[dict[str, any]] {
    w = ListDocuments();
    root spawn w;
    return w.docs;
}

walker GetDocument {
    has target_id: str = "";
    has result: dict[str, any] | None = None;

    can start with Root entry {
        visit [here -->][?:Document];
    }

    can each with Document entry {
        if here.id == self.target_id {
            self.result = {
                "id": here.id,
                "title": here.title,
                "text": here.text,
                "shared_with": here.shared_with
            };
        }
    }
}

def:protect get_document(doc_id: str) -> dict[str, any] | None {
    w = GetDocument();
    w.target_id = doc_id;
    root spawn w;
    return w.result;
}

def:protect create_document(title: str, text: str = "") -> str {
    all_docs = [root -->][?:Document];
    id: str = str(len(all_docs) + 1);
    doc = root ++> Document(id=id, title=title, text=text);
    return id;
}

def:protect update_document(doc_id: str, title: str, text: str) -> bool {
    for doc in [root -->][?:Document] {
        if doc.id == doc_id {
            doc.title = title;
            doc.text = text;
            return True;
        }
    }
    return False;
}

def:protect delete_document(doc_id: str) -> bool {
    return False;
}

def:protect share_document(doc_id: str, username: str) -> bool {
    for doc in [root -->][?:Document] {
        if doc.id == doc_id {
            if username not in doc.shared_with {
                doc.shared_with.append(username);
            }
            return True;
        }
    }
    return False;
}

def:protect unshare_document(doc_id: str, username: str) -> bool {
    for doc in [root -->][?:Document] {
        if doc.id == doc_id {
            if username in doc.shared_with {
                doc.shared_with.remove(username);
            }
            return True;
        }
    }
    return False;
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
