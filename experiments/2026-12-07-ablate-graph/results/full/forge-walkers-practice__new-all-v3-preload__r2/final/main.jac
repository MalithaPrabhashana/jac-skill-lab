import from store {
    Place, RoadInfo, add_place, list_places, remove_place,
    add_road, remove_road, list_roads,
    get_place, find_shortest_path
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
