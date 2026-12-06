import from store { Entry, Draft, add_entry, list_entries, delete_entry, set_draft, get_draft, clear_draft }

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
