import from store {
    FeedbackCard, FeedbackDetail, add_entry, list_entries, get_entry
}

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
