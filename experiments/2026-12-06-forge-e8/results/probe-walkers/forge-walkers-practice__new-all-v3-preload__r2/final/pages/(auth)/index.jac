import from store {
    Place, add_place, remove_place, add_road, remove_road,
    find_shortest_path, ListPlaces, ListRoads
}

def:pub Dashboard -> JsxPage {
    has places: list[Place] = [],
        roads: list[dict[str, any]] = [],
        newPlace: str = "",
        fromPlace: str = "",
        toPlace: str = "",
        distance: str = "",
        startPlace: str = "",
        endPlace: str = "",
        route: dict[str, any] | None = None,
        error: str = "";

    can with entry { load(); }

    async def load {
        res = root spawn ListPlaces();
        places = res.reports;

        res_roads = root spawn ListRoads();
        roads = res_roads.reports;
    }

    async def addPlace {
        newPlace = newPlace.strip();
        if not newPlace {
            error = "Place name cannot be empty";
            return;
        }
        made: Place | None = None;
        made = await add_place(newPlace);
        if made is None {
            error = "Failed to add place";
            return;
        }
        error = "";
        newPlace = "";
        await load();
    }

    async def addRoad {
        if not fromPlace or not toPlace or not distance {
            error = "Please fill in all fields";
            return;
        }

        dist_float: float = 0.0;
        if distance.strip().isdigit() {
            dist_float = float(distance.strip());
        } else {
            error = "Distance must be a number";
            return;
        }

        success: bool = False;
        success = await add_road(fromPlace, toPlace, dist_float);
        if not success {
            error = "Failed to add road";
            return;
        }
        error = "";
        fromPlace = "";
        toPlace = "";
        distance = "";
        await load();
    }

    async def removeRoad(from_id: str, to_id: str) {
        success: bool = False;
        success = await remove_road(from_id, to_id);
        if success {
            await load();
        }
    }

    async def deletePlace(place_id: str) {
        success: bool = False;
        success = await remove_place(place_id);
        if success {
            await load();
        }
    }

    async def findRoute {
        if not startPlace or not endPlace {
            error = "Please select start and end places";
            return;
        }

        result: dict[str, any] | None = None;
        result = await find_shortest_path(startPlace, endPlace);
        if result is None {
            error = "No route found between these places";
            route = None;
            return;
        }
        error = "";
        route = result;
    }

    <div style={{"fontFamily": "sans-serif", "padding": "20px", "maxWidth": "1200px", "margin": "0 auto"}}>
        <h1>Trip Planner</h1>

        <div style={{"display": "grid", "gridTemplateColumns": "1fr 1fr", "gap": "20px"}}>
            <div>
                <h2>Places</h2>
                <div style={{"marginBottom": "20px", "border": "1px solid #ddd", "padding": "15px", "borderRadius": "5px"}}>
                    <input placeholder="New place name" value={newPlace}
                        onChange={lambda (e: ChangeEvent) { newPlace = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}
                        onKeyPress={lambda (e: KeyboardEvent) { if e.key == "Enter" { addPlace(); } }}/>
                    <button onClick={lambda { addPlace(); }} style={{"width": "100%", "padding": "8px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Add Place</button>
                </div>

                <div style={{"marginBottom": "30px"}}>
                    {len(places) == 0 and <p style={{"color": "#999"}}>No places yet</p>}
                    {places and <ul style={{"listStyle": "none", "padding": "0"}}>
                        {[
                            <li key={jid(p)} style={{"padding": "8px", "border": "1px solid #eee", "marginBottom": "5px", "borderRadius": "3px", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                                <span>{p.name}</span>
                                <button onClick={lambda { deletePlace(jid(p)); }} style={{"padding": "4px 8px", "backgroundColor": "#f44336", "color": "white", "border": "none", "borderRadius": "3px", "cursor": "pointer", "fontSize": "12px"}}>Delete</button>
                            </li>
                            for p in places
                        ]}
                    </ul>}
                </div>

                <h2>Roads</h2>
                <div style={{"marginBottom": "20px", "border": "1px solid #ddd", "padding": "15px", "borderRadius": "5px"}}>
                    <select value={fromPlace}
                        onChange={lambda (e: ChangeEvent) { fromPlace = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}>
                        <option value="">From place</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                    </select>
                    <select value={toPlace}
                        onChange={lambda (e: ChangeEvent) { toPlace = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}>
                        <option value="">To place</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                    </select>
                    <input placeholder="Distance (km)" type="number" value={distance}
                        onChange={lambda (e: ChangeEvent) { distance = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}/>
                    <button onClick={lambda { addRoad(); }} style={{"width": "100%", "padding": "8px", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Add Road</button>
                </div>

                <div>
                    {len(roads) == 0 and <p style={{"color": "#999"}}>No roads yet</p>}
                    {roads and <ul style={{"listStyle": "none", "padding": "0"}}>
                        {[
                            <li key={r["from"] + "-" + r["to"]} style={{"padding": "10px", "border": "1px solid #eee", "marginBottom": "5px", "borderRadius": "3px", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                                <span>{r["from_name"]} → {r["to_name"]} ({r["distance"]} km)</span>
                                <button onClick={lambda { removeRoad(r["from"], r["to"]); }} style={{"padding": "4px 8px", "backgroundColor": "#f44336", "color": "white", "border": "none", "borderRadius": "3px", "cursor": "pointer", "fontSize": "12px"}}>Delete</button>
                            </li>
                            for r in roads
                        ]}
                    </ul>}
                </div>
            </div>

            <div>
                <h2>Find Route</h2>
                <div style={{"border": "1px solid #ddd", "padding": "15px", "borderRadius": "5px", "marginBottom": "20px"}}>
                    <select value={startPlace}
                        onChange={lambda (e: ChangeEvent) { startPlace = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}>
                        <option value="">Start place</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                    </select>
                    <select value={endPlace}
                        onChange={lambda (e: ChangeEvent) { endPlace = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}>
                        <option value="">End place</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                    </select>
                    <button onClick={lambda { findRoute(); }} style={{"width": "100%", "padding": "10px", "backgroundColor": "#FF9800", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>Find Route</button>
                </div>

                {error and <p style={{"color": "red", "marginBottom": "20px", "padding": "10px", "backgroundColor": "#ffebee", "borderRadius": "4px"}}>{error}</p>}

                {route and <div style={{"backgroundColor": "#e8f5e9", "padding": "15px", "borderRadius": "5px"}}>
                    <h3 style={{"marginTop": "0", "color": "#2e7d32"}}>Route Found!</h3>
                    <p style={{"marginBottom": "15px"}}><strong>Total Distance:</strong> {route["distance"]} km</p>
                    <p style={{"marginBottom": "10px"}}><strong>Stops:</strong></p>
                    <ol style={{"paddingLeft": "20px"}}>
                        {[<li key={stop} style={{"marginBottom": "5px"}}>{stop}</li> for stop in route["path"]]}
                    </ol>
                </div>}
            </div>
        </div>
    </div>
}
