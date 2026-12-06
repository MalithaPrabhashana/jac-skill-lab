import jaclang;
import time;

node Entry {
    has id: str,
        title: str,
        text: str,
        created_at: float;
}

def:protect add_entry(title: str, text: str) -> Entry | None {
    if not title.strip() or not text.strip() { return None; }
    ts: float = time.time();
    e_node = Entry(id="", title=title.strip(), text=text.strip(), created_at=ts);
    root ++> e_node;
    e_node.id = jaclang.jid(e_node);
    return e_node;
}

def:protect list_entries -> list[Entry] {
    return sorted([root -->][?:Entry], key=lambda (en: Entry) -> float { return -en.created_at; });
}

def:protect get_entry(entry_id: str) -> Entry | None {
    for en in [root -->][?:Entry] {
        if jaclang.jid(en) == entry_id { return en; }
    }
    return None;
}

def:protect update_entry(entry_id: str, title: str, text: str) -> bool {
    for en in [root -->][?:Entry] {
        if jaclang.jid(en) == entry_id {
            if title.strip() { en.title = title.strip(); }
            if text.strip() { en.text = text.strip(); }
            return True;
        }
    }
    return False;
}

def:protect delete_entry(entry_id: str) -> bool {
    for en in [root -->][?:Entry] {
        if jaclang.jid(en) == entry_id {
            del en;
            return True;
        }
    }
    return False;
}
