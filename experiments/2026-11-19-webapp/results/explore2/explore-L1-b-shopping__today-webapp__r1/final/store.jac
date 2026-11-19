import from jaclang { JacRuntime as Jac }

node Item {
    has name: str;
}

def:pub list_items -> list[Item] {
    return [root -->][?:Item];
}

def:pub add_item(name: str) -> Item | None {
    trimmed = name.strip();
    if len(trimmed) == 0 {
        return None;
    }
    return root ++> Item(name=trimmed);
}

def:pub remove_item(id: str) -> bool {
    for i in [root -->][?:Item] {
        if jid(i) == id {
            Jac.destroy(i);
            return True;
        }
    }
    return False;
}
