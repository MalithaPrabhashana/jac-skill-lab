import from notes_server {
    list_notes, create_note, update_note, delete_note,
    link_notes, unlink_notes, search_notes, get_note, summarize_note, ask_notes,
}

import ".styles/global.css";

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
