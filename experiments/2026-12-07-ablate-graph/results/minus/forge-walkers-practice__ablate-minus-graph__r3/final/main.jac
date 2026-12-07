import from store {
    Place, add_place, list_places, add_road, list_roads,
    get_place, find_shortest_path, get_path_distance, remove_place, remove_road
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
