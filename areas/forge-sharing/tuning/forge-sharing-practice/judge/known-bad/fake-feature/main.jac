import from store {
    Doc, DocSummary, DocView,
    ensure_profile, add_doc, list_docs, get_doc, get_shared_doc, update_doc, share_doc, shared_with_me
}

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
