"""Pantry app entry point: wires the server walkers to the client router."""

import from pantry { AddItem, ListItems, UseItem }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
