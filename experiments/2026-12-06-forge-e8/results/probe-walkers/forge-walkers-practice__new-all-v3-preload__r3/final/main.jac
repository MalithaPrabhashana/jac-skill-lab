import from store {
    Place, add_place, list_places, remove_place,
    add_road, list_roads, get_place, find_shortest_path
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
