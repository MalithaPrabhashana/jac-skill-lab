import from store { Place, add_place, add_road, get_places, get_roads, find_route, remove_place, remove_road }

def:pub PlannerPage -> JsxPage {
    has places: list[Place] = [],
        roads: list[tuple[str, str, float]] = [],
        newPlaceName: str = "",
        fromPlaceId: str = "",
        toPlaceId: str = "",
        roadDistance: str = "",
        startId: str = "",
        endId: str = "",
        route: list[tuple[str, float]] | None = None,
        routeError: str = "",
        placeError: str = "",
        roadError: str = "";

    can with entry { load(); }

    async def load {
        places = await get_places();
        roads = await get_roads();
    }

    async def addPlace {
        placeError = "";
        result: Place | None = None;
        result = await add_place(newPlaceName);
        if result is None {
            placeError = "Failed to add place";
            return;
        }
        newPlaceName = "";
        await load();
    }

    async def addRoad {
        roadError = "";
        if not fromPlaceId or not toPlaceId {
            roadError = "Select both places";
            return;
        }
        distance: float = 0.0;
        distance = float(roadDistance.strip());
        ok: bool = False;
        ok = await add_road(fromPlaceId, toPlaceId, distance);
        if not ok {
            roadError = "Failed to add road";
            return;
        }
        fromPlaceId = "";
        toPlaceId = "";
        roadDistance = "";
        await load();
    }

    async def findRoute {
        routeError = "";
        route = None;
        if not startId or not endId {
            routeError = "Select start and destination";
            return;
        }
        result: list[tuple[str, float]] | None = None;
        result = await find_route(startId, endId);
        if result is None {
            routeError = "No route found";
            return;
        }
        route = result;
    }

    async def deletePlace(place_id: str) {
        await remove_place(place_id);
        await load();
    }

    async def deleteRoad(from_id: str, to_id: str) {
        await remove_road(from_id, to_id);
        await load();
    }

    return <div style={{"display": "grid", "gridTemplateColumns": "1fr 1fr", "gap": "30px"}}>
        <div>
            <h2>Places</h2>
            <div style={{"marginBottom": "15px"}}>
                <input placeholder="Place name" value={newPlaceName}
                    onChange={lambda (e: ChangeEvent) { newPlaceName = e.target.value; }}
                    style={{"display": "block", "width": "100%", "padding": "8px", "marginBottom": "8px", "boxSizing": "border-box"}}/>
                <button onClick={lambda { addPlace(); }} style={{"width": "100%", "padding": "8px", "cursor": "pointer"}}>Add Place</button>
            </div>
            {placeError and <p style={{"color": "red"}}>{placeError}</p>}
            <ul style={{"listStyle": "none", "padding": "0"}}>
                {[
                    <li key={jid(p)} style={{"padding": "10px", "border": "1px solid #ddd", "marginBottom": "8px", "borderRadius": "4px"}}>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                            <span>{p.name}</span>
                            <button onClick={lambda { deletePlace(jid(p)); }} style={{"padding": "4px 8px", "cursor": "pointer", "fontSize": "12px"}}>Delete</button>
                        </div>
                    </li>
                    for p in places
                ]}
            </ul>
        </div>

        <div>
            <h2>Roads</h2>
            <div style={{"marginBottom": "15px"}}>
                <select value={fromPlaceId}
                    onChange={lambda (e: ChangeEvent) { fromPlaceId = e.target.value; }}
                    style={{"display": "block", "width": "100%", "padding": "8px", "marginBottom": "8px", "boxSizing": "border-box"}}>
                    <option value="">From place...</option>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                </select>
                <select value={toPlaceId}
                    onChange={lambda (e: ChangeEvent) { toPlaceId = e.target.value; }}
                    style={{"display": "block", "width": "100%", "padding": "8px", "marginBottom": "8px", "boxSizing": "border-box"}}>
                    <option value="">To place...</option>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                </select>
                <input placeholder="Distance" value={roadDistance} type="number" step="0.1"
                    onChange={lambda (e: ChangeEvent) { roadDistance = e.target.value; }}
                    style={{"display": "block", "width": "100%", "padding": "8px", "marginBottom": "8px", "boxSizing": "border-box"}}/>
                <button onClick={lambda { addRoad(); }} style={{"width": "100%", "padding": "8px", "cursor": "pointer"}}>Add Road</button>
            </div>
            {roadError and <p style={{"color": "red"}}>{roadError}</p>}
            <ul style={{"listStyle": "none", "padding": "0"}}>
                {[
                    <li key={f"{r[0]}-{r[1]}"} style={{"padding": "10px", "border": "1px solid #ddd", "marginBottom": "8px", "borderRadius": "4px"}}>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                            <span>
                                {[p.name for p in places if jid(p) == r[0]][0] if [p for p in places if jid(p) == r[0]] else "?"} →
                                {[p.name for p in places if jid(p) == r[1]][0] if [p for p in places if jid(p) == r[1]] else "?"} ({r[2]})
                            </span>
                            <button onClick={lambda { deleteRoad(r[0], r[1]); }} style={{"padding": "4px 8px", "cursor": "pointer", "fontSize": "12px"}}>Delete</button>
                        </div>
                    </li>
                    for r in roads
                ]}
            </ul>
        </div>

        <div style={{"gridColumn": "1 / -1", "marginTop": "30px", "padding": "20px", "border": "2px solid #007bff", "borderRadius": "8px", "backgroundColor": "#f0f8ff"}}>
            <h2>Find Route</h2>
            <div style={{"display": "grid", "gridTemplateColumns": "1fr 1fr", "gap": "15px", "marginBottom": "15px"}}>
                <select value={startId}
                    onChange={lambda (e: ChangeEvent) { startId = e.target.value; }}
                    style={{"padding": "8px", "boxSizing": "border-box"}}>
                    <option value="">Start from...</option>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                </select>
                <select value={endId}
                    onChange={lambda (e: ChangeEvent) { endId = e.target.value; }}
                    style={{"padding": "8px", "boxSizing": "border-box"}}>
                    <option value="">Go to...</option>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                </select>
            </div>
            <button onClick={lambda { findRoute(); }} style={{"width": "100%", "padding": "10px", "cursor": "pointer", "fontSize": "16px", "fontWeight": "bold"}}>Find Route</button>
            {routeError and <p style={{"color": "red", "marginTop": "15px"}}>{routeError}</p>}
            {route and <div style={{"marginTop": "15px"}}>
                <h3>Route Found:</h3>
                <ol style={{"backgroundColor": "white", "padding": "15px", "borderRadius": "4px"}}>
                    {[
                        <li key={i} style={{"marginBottom": "8px"}}>
                            <div>{stop[0]}</div>
                            <div style={{"fontSize": "12px", "color": "#666"}}>Cumulative: {f"{stop[1]:.1f}"}</div>
                        </li>
                        for (i, stop) in enumerate(route)
                    ]}
                </ol>
                <p style={{"fontSize": "18px", "fontWeight": "bold", "marginTop": "15px"}}>Total Distance: {f"{route[-1][1]:.1f}"}</p>
            </div>}
        </div>
    </div>;
}
