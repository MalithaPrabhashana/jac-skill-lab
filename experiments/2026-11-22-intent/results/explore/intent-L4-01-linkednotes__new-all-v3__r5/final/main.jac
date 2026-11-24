import "./styles/app.css";

import from store {
    Note, RelatedNote,
    add_note, list_notes, get_note, update_note, delete_note,
    link_notes, unlink_notes, direct_links, linkable_notes, related_notes
}
import from ai { summarize_note, ask_about_notes }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
