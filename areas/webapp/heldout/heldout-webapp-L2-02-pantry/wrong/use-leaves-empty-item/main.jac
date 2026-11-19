"""Pantry app entry: server API plus the file-routed client."""

import from pantry { Item, AddItem, ListItems, UseItem }

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
