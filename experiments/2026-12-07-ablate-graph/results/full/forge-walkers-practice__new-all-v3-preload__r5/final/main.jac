import from store {
    Place, add_place, list_places, add_road, list_roads, remove_place,
    remove_road, find_shortest_path, PathResult
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
