import from store {
    ensure_profile, set_username, add_doc, list_docs, get_doc,
    update_doc, delete_doc, share_doc, shared_with_me, get_shared_doc
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
