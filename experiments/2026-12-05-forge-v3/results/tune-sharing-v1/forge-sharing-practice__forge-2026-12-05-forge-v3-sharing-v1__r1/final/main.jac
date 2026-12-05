import from store { Document, add_document, list_documents, update_document, delete_document, share_document, get_document, get_username, set_username, list_shared_documents }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
