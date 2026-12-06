import from store { Entry, add_entry, list_entries, remove_entry, GetEntries }

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
