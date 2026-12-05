import from store {
    Document, DocumentShare, create_document, list_documents, get_document,
    update_document, delete_document, share_document, unshare_document,
    ListDocuments, ListSharedDocuments, ListSharedWith
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
