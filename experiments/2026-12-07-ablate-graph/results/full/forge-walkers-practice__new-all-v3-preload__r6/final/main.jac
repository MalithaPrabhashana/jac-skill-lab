import from store {
    Place, add_place, list_places, remove_place,
    add_road, list_roads, remove_road, get_route, RouteResult
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
