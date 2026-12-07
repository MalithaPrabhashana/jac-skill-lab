import from store {
    Place,
    add_place,
    list_places,
    remove_place,
    add_road,
    remove_road,
    get_roads,
    shortest_path
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
