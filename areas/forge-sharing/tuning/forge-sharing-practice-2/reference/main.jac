import from store {
    ShoppingList, Item, ListSummary, ListView,
    ensure_profile, add_list, list_lists, get_list, get_shared_list,
    add_item, set_item_done, share_list, shared_with_me
}

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
