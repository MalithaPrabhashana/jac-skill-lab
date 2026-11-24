import from store {
    Document, add_document, list_documents, get_document,
    update_document, delete_document, share_document, get_shared_docs
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
