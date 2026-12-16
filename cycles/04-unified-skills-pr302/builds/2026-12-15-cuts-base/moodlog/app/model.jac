"""What the server and the pages both speak of: a journal entry as it crosses between them."""

obj EntryView {
    has id: str,
        date: str,
        mood: int,
        tags: list[str],
        note: str;
}
