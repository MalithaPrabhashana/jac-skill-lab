import from store {
    Document,
    SharedDocument,
    add_document,
    list_documents,
    get_document,
    update_document,
    delete_document,
    list_shared_with_me,
    get_shared_document,
    share_document
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
