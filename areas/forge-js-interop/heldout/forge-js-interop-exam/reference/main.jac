import from store { Entry, EntrySummary, add_entry, list_entries, delete_entry }

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
