import from store {
    Place, add_place, list_places, add_road,
    get_shortest_path, remove_place, remove_road
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
