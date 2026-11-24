import from models { Note, Links }
import from notes { get_note }

def:pub get_related_notes(note_id: str) -> list[dict[str, str]] {
    note = get_note(note_id);
    if note is None { return []; }
    result: list[dict[str, str]] = [];
    seen: list[str] = [note_id];
    for linked in [note ->:Links:->] {
        link_id = jid(linked);
        if link_id not in seen {
            seen.append(link_id);
            result.append({
                "id": link_id,
                "title": linked.title,
                "depth": "1"
            });
            for double_linked in [linked ->:Links:->] {
                dl_id = jid(double_linked);
                if dl_id not in seen {
                    seen.append(dl_id);
                    result.append({
                        "id": dl_id,
                        "title": double_linked.title,
                        "depth": "2"
                    });
                }
            }
        }
    }
    return result;
}
