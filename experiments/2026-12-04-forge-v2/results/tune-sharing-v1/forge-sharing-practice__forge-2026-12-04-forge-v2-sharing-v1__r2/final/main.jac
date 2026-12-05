import from store {
    Document, Share,
    create_document, list_my_documents, get_document,
    update_document, share_document, get_shared_users, delete_document
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
