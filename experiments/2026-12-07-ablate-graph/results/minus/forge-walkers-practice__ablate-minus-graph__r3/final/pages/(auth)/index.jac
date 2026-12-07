import from store {
    Place, add_place, list_places, add_road, list_roads,
    get_place, find_shortest_path, get_path_distance, remove_place, remove_road
}

def:pub HomePage -> JsxPage {
    has places: list[Place] = [],
        roads: list[tuple[str, str, float]] = [],
        newPlaceName: str = "",
        fromPlaceId: str = "",
        toPlaceId: str = "",
        distance: str = "",
        path: list[str] = [],
        pathDistance: float = 0.0,
        selectedStart: str = "",
        selectedEnd: str = "",
        placeError: str = "",
        roadError: str = "",
        pathError: str = "";

    can with entry { load(); }

    async def load {
        places = await list_places();
        roads = await list_roads();
        path = [];
        pathDistance = 0.0;
        placeError = "";
        roadError = "";
        pathError = "";
    }

    async def addPlace {
        placeError = "";
        if not newPlaceName.strip() {
            placeError = "Place name required";
            return;
        }
        made: Place | None = None;
        made = await add_place(newPlaceName);
        if made is None {
            placeError = "Place already exists";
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
        if not distance.strip() {
            roadError = "Enter distance";
            return;
        }
        d: float = 0.0;
        distStr: str = distance.strip();
        if not distStr.replace(".", "", 1).isdigit() {
            roadError = "Invalid distance";
            return;
        }
        d = float(distStr);
        if d <= 0 {
            roadError = "Distance must be positive";
            return;
        }
        ok: bool = False;
        ok = await add_road(fromPlaceId, toPlaceId, d);
        if not ok {
            roadError = "Could not add road";
            return;
        }
        fromPlaceId = "";
        toPlaceId = "";
        distance = "";
        await load();
    }

    async def findPath {
        pathError = "";
        if not selectedStart or not selectedEnd {
            pathError = "Select start and destination";
            return;
        }
        if selectedStart == selectedEnd {
            pathError = "Start and destination must be different";
            return;
        }
        p: list[str] | None = None;
        p = await find_shortest_path(selectedStart, selectedEnd);
        if p is None {
            pathError = "No route found";
            path = [];
            pathDistance = 0.0;
            return;
        }
        path = p;
        d: float = 0.0;
        d = await get_path_distance(p);
        pathDistance = d;
    }

    async def doRemovePlace(place_id: str) {
        ok: bool = False;
        ok = await remove_place(place_id);
        if ok { await load(); }
    }

    async def doRemoveRoad(from_id: str, to_id: str) {
        ok: bool = False;
        ok = await remove_road(from_id, to_id);
        if ok { await load(); }
    }

    def get_place_name(place_id: str) -> str {
        for place in places {
            if jid(place) == place_id { return place.name; }
        }
        return place_id;
    }

    <div>
        <div style={{"display": "grid", "gridTemplateColumns": "1fr 1fr", "gap": "30px"}}>
            <div>
                <h2>Places</h2>
                <input placeholder="New place" value={newPlaceName}
                    onChange={lambda (e: ChangeEvent) { newPlaceName = e.target.value; }}
                    style={{"width": "100%", "padding": "8px", "marginBottom": "8px", "border": "1px solid #ccc", "borderRadius": "4px"}}/>
                <button onClick={lambda { addPlace(); }} style={{"width": "100%", "padding": "8px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "marginBottom": "10px"}}>Add Place</button>

                {placeError and <p style={{"color": "#d32f2f"}}>{placeError}</p>}

                {len(places) == 0 and <p style={{"color": "#999"}}>No places yet</p>}
                {[
                    <div key={jid(p)} style={{"padding": "8px", "borderBottom": "1px solid #eee", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                        <span>{p.name}</span>
                        <button onClick={lambda { doRemovePlace(jid(p)); }} style={{"padding": "4px 8px", "backgroundColor": "#ff4444", "color": "white", "border": "none", "borderRadius": "3px", "cursor": "pointer", "fontSize": "12px"}}>Remove</button>
                    </div>
                    for p in places
                ]}
            </div>

            <div>
                <h2>Roads</h2>
                <select value={fromPlaceId}
                    onChange={lambda (e: ChangeEvent) { fromPlaceId = e.target.value; }}
                    style={{"width": "100%", "padding": "8px", "marginBottom": "8px", "border": "1px solid #ccc", "borderRadius": "4px"}}>
                    <option value="">From place...</option>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                </select>

                <select value={toPlaceId}
                    onChange={lambda (e: ChangeEvent) { toPlaceId = e.target.value; }}
                    style={{"width": "100%", "padding": "8px", "marginBottom": "8px", "border": "1px solid #ccc", "borderRadius": "4px"}}>
                    <option value="">To place...</option>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                </select>

                <input placeholder="Distance (km)" type="number" value={distance}
                    onChange={lambda (e: ChangeEvent) { distance = e.target.value; }}
                    style={{"width": "100%", "padding": "8px", "marginBottom": "8px", "border": "1px solid #ccc", "borderRadius": "4px"}}/>

                <button onClick={lambda { addRoad(); }} style={{"width": "100%", "padding": "8px", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "marginBottom": "10px"}}>Add Road</button>

                {roadError and <p style={{"color": "#d32f2f"}}>{roadError}</p>}

                {len(roads) == 0 and <p style={{"color": "#999"}}>No roads yet</p>}
                {[
                    <div key={r[0] + r[1]} style={{"padding": "8px", "borderBottom": "1px solid #eee", "display": "flex", "justifyContent": "space-between"}}>
                        <span>{get_place_name(r[0])} to {get_place_name(r[1])}: {r[2]} km</span>
                        <button onClick={lambda { doRemoveRoad(r[0], r[1]); }} style={{"padding": "4px 8px", "backgroundColor": "#ff4444", "color": "white", "border": "none", "borderRadius": "3px", "cursor": "pointer", "fontSize": "12px"}}>Remove</button>
                    </div>
                    for r in roads
                ]}
            </div>
        </div>

        <div style={{"marginTop": "30px", "borderTop": "2px solid #ccc", "paddingTop": "30px"}}>
            <h2>Find Shortest Route</h2>
            <div style={{"display": "grid", "gridTemplateColumns": "1fr 1fr 1fr", "gap": "15px", "marginBottom": "20px"}}>
                <select value={selectedStart}
                    onChange={lambda (e: ChangeEvent) { selectedStart = e.target.value; }}
                    style={{"padding": "10px", "border": "1px solid #ccc", "borderRadius": "4px"}}>
                    <option value="">Starting place...</option>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                </select>

                <select value={selectedEnd}
                    onChange={lambda (e: ChangeEvent) { selectedEnd = e.target.value; }}
                    style={{"padding": "10px", "border": "1px solid #ccc", "borderRadius": "4px"}}>
                    <option value="">Destination...</option>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                </select>

                <button onClick={lambda { findPath(); }} style={{"padding": "10px", "backgroundColor": "#FF9800", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>Find Route</button>
            </div>

            {pathError and <p style={{"color": "#d32f2f", "fontSize": "16px"}}>{pathError}</p>}

            {<div style={{"backgroundColor": "#f0f0f0", "padding": "20px", "borderRadius": "8px", "border": "2px solid #4CAF50"}}>
                <h3>Route Found!</h3>
                <p style={{"fontSize": "18px", "fontWeight": "bold", "marginBottom": "15px"}}>📍 Total Distance: {pathDistance} km</p>
                <div style={{"backgroundColor": "white", "padding": "15px", "borderRadius": "4px"}}>
                    <h4>Stops in order:</h4>
                    <ol>
                        {[
                            <li key={pid}>{get_place_name(pid)}</li>
                            for pid in path
                        ]}
                    </ol>
                </div>
            </div> if len(path) > 0 else <></>}
        </div>
    </div>
}
