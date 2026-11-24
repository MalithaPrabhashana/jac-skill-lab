"""Posts and the feed, from the Python data layer."""

import pronet_store;
import from store { owner }

obj PostView {
    has author: str = "",
        text: str = "";
}

def:protect add_post(person_id: str, text: str) -> bool {
    ok: any = pronet_store.add_post(owner(), person_id, text);
    return bool(ok);
}

def:protect feed(person_id: str) -> list[PostView] {
    rows: any = pronet_store.feed(owner(), person_id);
    return [PostView(author=d["author"], text=d["text"]) for d in rows];
}
