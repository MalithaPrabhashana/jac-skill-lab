node Document {
    has title: str,
        text: str;
}

def:protect create_document(title: str) -> Document {
    return root ++> Document(title=title, text="");
}

def:protect list_documents -> list[Document] {
    return [root -->][?:Document];
}

def:protect get_document(doc_id: str) -> Document | None {
    for d in [root -->][?:Document] {
        if jid(d) == doc_id {
            return d;
        }
    }
    return None;
}

def:protect update_document(doc_id: str, title: str, text: str) -> bool {
    for d in [root -->][?:Document] {
        if jid(d) == doc_id {
            d.title = title;
            d.text = text;
            return True;
        }
    }
    return False;
}

def:protect delete_document(doc_id: str) -> bool {
    for d in [root -->][?:Document] {
        if jid(d) == doc_id {
            del d;
            return True;
        }
    }
    return False;
}

def:protect share_document(doc_id: str, username: str) -> dict[str, any] {
    for d in [root -->][?:Document] {
        if jid(d) == doc_id {
            return {"success": True, "doc_id": doc_id, "shared_with": username};
        }
    }
    return {"success": False};
}

def:protect get_document_for_sharing(doc_id: str) -> dict[str, any] | None {
    for d in [root -->][?:Document] {
        if jid(d) == doc_id {
            return {"id": doc_id, "title": d.title, "text": d.text};
        }
    }
    return None;
}
