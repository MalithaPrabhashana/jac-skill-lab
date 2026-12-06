import from store { JournalEntry, add_entry, list_entries, remove_entry }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
