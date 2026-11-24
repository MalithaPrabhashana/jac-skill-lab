"""Pantry - entry point."""

import from pantry { Item, AddItem, ListItems, UseItem }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
