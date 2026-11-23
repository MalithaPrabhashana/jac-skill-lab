import from store { Document, SharedDocument, add_document, list_my_documents, update_document, delete_document, share_document, get_document, GetSharedDocuments, get_current_user }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
