"""Shopping lists on the user's root, shared with one other user by username so both of them
can add and check off items on the shared list."""

import from jaclang { JacRuntime as Jac }
import from uuid { UUID }

obj Item {
    has text: str = "",
        done: bool = False;
}

node ShoppingList {
    has name: str = "",
        items: list[Item] = [];
}

node Profile {
    has username: str;
}

obj ListSummary {
    has id: str = "",
        name: str = "";
}

obj ListView {
    has id: str = "",
        name: str = "",
        items: list[Item] = [];
}

def find_own_list(list_id: str) -> ShoppingList | None {
    for l in [root -->][?:ShoppingList] {
        if jid(l) == list_id {
            return l;
        }
    }
    return None;
}

def find_shared_list(list_id: str) -> ShoppingList | None {
    for r in allroots() {
        if jid(r) == jid(root) {
            continue;
        }
        for l in [r -->][?:ShoppingList] {
            if jid(l) == list_id {
                return l;
            }
        }
    }
    return None;
}

def find_reachable_list(list_id: str) -> ShoppingList | None {
    found = find_own_list(list_id);
    if found is not None {
        return found;
    }
    return find_shared_list(list_id);
}

def find_root_by_username(username: str) -> Root | None {
    for r in allroots() {
        for p in [r -->][?:Profile] {
            if p.username == username {
                return r;
            }
        }
    }
    return None;
}

def:protect ensure_profile(username: str) -> None {
    profiles = [root -->][?:Profile];
    if len(profiles) > 0 {
        return;
    }
    made = root ++> Profile(username=username.strip());
    grant(made, level=AccessLevel.READ);
}

def:protect add_list(name: str) -> ListSummary | None {
    clean = name.strip();
    if clean == "" {
        return None;
    }
    made = root ++> ShoppingList(name=clean);
    return ListSummary(id=jid(made), name=clean);
}

def:protect list_lists -> list[ListSummary] {
    return [ListSummary(id=jid(l), name=l.name) for l in [root -->][?:ShoppingList]];
}

def:protect get_list(list_id: str) -> ListView | None {
    l = find_own_list(list_id);
    if l is None {
        return None;
    }
    return ListView(id=list_id, name=l.name, items=l.items);
}

def:protect get_shared_list(list_id: str) -> ListView | None {
    l = find_shared_list(list_id);
    if l is None {
        return None;
    }
    return ListView(id=list_id, name=l.name, items=l.items);
}

def:protect add_item(list_id: str, text: str) -> bool {
    clean = text.strip();
    if clean == "" {
        return False;
    }
    l = find_reachable_list(list_id);
    if l is None {
        return False;
    }
    l.items = l.items + [Item(text=clean, done=False)];
    return True;
}

def:protect set_item_done(list_id: str, index: int, done: bool) -> bool {
    l = find_reachable_list(list_id);
    if l is None or index < 0 or index >= len(l.items) {
        return False;
    }
    rebuilt: list[Item] = [];
    pos = 0;
    for it in l.items {
        if pos == index {
            rebuilt.append(Item(text=it.text, done=done));
        } else {
            rebuilt.append(Item(text=it.text, done=it.done));
        }
        pos += 1;
    }
    l.items = rebuilt;
    return True;
}

def:protect share_list(list_id: str, username: str) -> bool {
    l = find_own_list(list_id);
    if l is None {
        return False;
    }
    target = find_root_by_username(username.strip());
    if target is None or jid(target) == jid(root) {
        return False;
    }
    for each_list in [root -->][?:ShoppingList] {
        Jac.allow_root(each_list, UUID(jid(target)), AccessLevel.WRITE);  # jac:ignore[E1053]
    }
    return True;
}

def:protect shared_with_me -> list[ListSummary] {
    result: list[ListSummary] = [];
    for r in allroots() {
        if jid(r) == jid(root) {
            continue;
        }
        for l in [r -->][?:ShoppingList] {
            result.append(ListSummary(id=jid(l), name=l.name));
        }
    }
    return result;
}
