import from store {
    Document, create_document, update_document, list_documents,
    get_document, delete_document, share_document, ListDocuments
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
