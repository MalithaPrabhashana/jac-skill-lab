def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}

node Root { }

node Document {
    has doc_id: str;
    has title: str;
    has text: str;
    has shared_with: list[str] = [];
}

def:protect create_document(title: str, text: str) -> dict[str, any] {
    has doc_id: str = str(len([root -->][?:Document])) + "_" + str(int(hash(title + text)) & 0xFFFF);
    has doc: Document = Document(
        doc_id=doc_id,
        title=title,
        text=text
    );
    root ++> doc;
    return {
        "id": doc_id,
        "title": title,
        "text": text,
        "shared_with": []
    };
}

def:protect get_my_documents -> list[dict[str, any]] {
    has docs: list[dict[str, any]] = [];
    for d in [root -->][?:Document] {
        docs.append({
            "id": d.doc_id,
            "title": d.title,
            "text": d.text,
            "shared_with": d.shared_with
        });
    }
    return docs;
}

def:protect get_document(doc_id: str) -> dict[str, any] | None {
    for d in [root -->][?:Document] {
        if d.doc_id == doc_id {
            return {
                "id": d.doc_id,
                "title": d.title,
                "text": d.text,
                "shared_with": d.shared_with
            };
        }
    }
    return None;
}

def:protect update_document(doc_id: str, title: str, text: str) -> bool {
    for d in [root -->][?:Document] {
        if d.doc_id == doc_id {
            d.title = title;
            d.text = text;
            return True;
        }
    }
    return False;
}

def:protect share_document(doc_id: str, with_username: str) -> bool {
    for d in [root -->][?:Document] {
        if d.doc_id == doc_id {
            if with_username not in d.shared_with {
                d.shared_with.append(with_username);
            }
            return True;
        }
    }
    return False;
}

def:protect delete_document(doc_id: str) -> bool {
    for d in [root -->][?:Document] {
        if d.doc_id == doc_id {
            del d;
            return True;
        }
    }
    return False;
}
