import from store {
    ensure_profile, add_document, list_documents, get_document,
    update_document, delete_document, share_document, list_shared_documents
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
