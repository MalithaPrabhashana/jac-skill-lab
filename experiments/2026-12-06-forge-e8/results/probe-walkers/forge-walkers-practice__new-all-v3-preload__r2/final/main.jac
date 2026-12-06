import from store {
    Place, add_place, remove_place, add_road, remove_road,
    find_shortest_path, ListPlaces, ListRoads
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
