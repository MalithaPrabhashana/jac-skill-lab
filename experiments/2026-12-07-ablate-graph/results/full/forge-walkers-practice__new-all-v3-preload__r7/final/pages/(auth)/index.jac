import from store { Place, add_place, list_places, add_road, list_roads, find_shortest_route, Route, RouteStep }

def:pub Home -> JsxPage {
    has places: list[Place] = [];
    has roads: list[tuple[str, str, float]] = [];
    has newPlaceName: str = "";
    has newRoadFrom: str = "";
    has newRoadTo: str = "";
    has newRoadDist: str = "";
    has routeFrom: str = "";
    has routeTo: str = "";
    has foundRoute: Route | None = None;
    has error: str = "";
    has success: str = "";

    def get_place_name(id: str) -> str {
        for p in places {
            if jid(p) == id { return p.name; }
        }
        return "Unknown";
    }

    can with entry { load(); }

    async def load {
        places = await list_places();
        roads = await list_roads();
        error = "";
        success = "";
    }

    async def addPlace {
        if not newPlaceName.strip() {
            error = "Place name cannot be empty";
            return;
        }
        result: Place | None = None;
        result = await add_place(newPlaceName);
        if result is None {
            error = "Failed to add place";
            return;
        }
        newPlaceName = "";
        success = "Place added!";
        await load();
    }

    async def addRoad {
        if not newRoadFrom or not newRoadTo or not newRoadDist.strip() {
            error = "All fields required";
            return;
        }
        dist_str = newRoadDist.strip();
        if not dist_str.replace(".", "").replace("-", "").isdigit() {
            error = "Distance must be a number";
            return;
        }
        distance: float = float(dist_str);
        if distance <= 0 {
            error = "Distance must be positive";
            return;
        }
        result: bool = False;
        result = await add_road(newRoadFrom, newRoadTo, distance);
        if not result {
            error = "Failed to add road";
            return;
        }
        newRoadFrom = "";
        newRoadTo = "";
        newRoadDist = "";
        success = "Road added!";
        await load();
    }

    async def findRoute {
        if not routeFrom or not routeTo {
            error = "Select both start and destination";
            return;
        }
        route: Route | None = None;
        route = await find_shortest_route(routeFrom, routeTo);
        if route is None {
            error = "No route found between these places";
            foundRoute = None;
            return;
        }
        foundRoute = route;
        error = "";
        success = "";
    }

    <div>
        <h1>Trip Planner</h1>

        <div style={{"display": "grid", "gridTemplateColumns": "1fr 1fr", "gap": "30px", "marginBottom": "30px"}}>
            <div style={{"border": "1px solid #ddd", "padding": "20px", "borderRadius": "8px"}}>
                <h2 style={{"marginTop": "0"}}>Places</h2>
                <div style={{"marginBottom": "15px", "paddingBottom": "15px", "borderBottom": "1px solid #eee"}}>
                    <input placeholder="New place name" value={newPlaceName}
                        onChange={lambda (e: ChangeEvent) { newPlaceName = e.target.value; }}
                        style={{"width": "calc(100% - 10px)", "padding": "8px 5px", "marginBottom": "8px", "borderRadius": "4px", "border": "1px solid #ccc", "boxSizing": "border-box"}}/>
                    <button onClick={lambda { addPlace(); }} style={{"width": "100%", "padding": "8px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Add Place</button>
                </div>
                <ul style={{"listStyle": "none", "padding": "0", "margin": "0"}}>
                    {[
                        <li key={jid(p)} style={{"padding": "8px", "backgroundColor": "#f5f5f5", "marginBottom": "5px", "borderRadius": "4px"}}>{p.name}</li>
                        for p in places
                    ]}
                </ul>
                {len(places) == 0 and <p style={{"color": "#999"}}>No places yet. Add one to start!</p>}
            </div>

            <div style={{"border": "1px solid #ddd", "padding": "20px", "borderRadius": "8px"}}>
                <h2 style={{"marginTop": "0"}}>Roads</h2>
                <div style={{"marginBottom": "15px", "paddingBottom": "15px", "borderBottom": "1px solid #eee"}}>
                    <select value={newRoadFrom} onChange={lambda (e: ChangeEvent) { newRoadFrom = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "marginBottom": "8px", "borderRadius": "4px", "border": "1px solid #ccc", "boxSizing": "border-box"}}>
                        <option value="">From...</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                    </select>
                    <select value={newRoadTo} onChange={lambda (e: ChangeEvent) { newRoadTo = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "marginBottom": "8px", "borderRadius": "4px", "border": "1px solid #ccc", "boxSizing": "border-box"}}>
                        <option value="">To...</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                    </select>
                    <input placeholder="Distance" type="text" value={newRoadDist}
                        onChange={lambda (e: ChangeEvent) { newRoadDist = e.target.value; }}
                        style={{"width": "calc(100% - 10px)", "padding": "8px 5px", "marginBottom": "8px", "borderRadius": "4px", "border": "1px solid #ccc", "boxSizing": "border-box"}}/>
                    <button onClick={lambda { addRoad(); }} style={{"width": "100%", "padding": "8px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Add Road</button>
                </div>
                <ul style={{"listStyle": "none", "padding": "0", "margin": "0"}}>
                    {[
                        <li key={f"{r[0]}-{r[1]}"} style={{"padding": "8px", "backgroundColor": "#f5f5f5", "marginBottom": "5px", "borderRadius": "4px", "fontSize": "14px"}}>
                            {get_place_name(r[0])} → {get_place_name(r[1])} ({r[2]} km)
                        </li>
                        for r in roads
                    ]}
                </ul>
                {len(roads) == 0 and <p style={{"color": "#999"}}>No roads yet. Add one between places!</p>}
            </div>
        </div>

        <div style={{"border": "1px solid #ddd", "padding": "20px", "borderRadius": "8px", "marginBottom": "30px"}}>
            <h2 style={{"marginTop": "0"}}>Find Shortest Route</h2>
            <div style={{"marginBottom": "15px"}}>
                <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>From:</label>
                <select value={routeFrom} onChange={lambda (e: ChangeEvent) { routeFrom = e.target.value; }}
                    style={{"width": "100%", "padding": "8px", "borderRadius": "4px", "border": "1px solid #ccc", "boxSizing": "border-box"}}>
                    <option value="">Select a place...</option>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                </select>
            </div>
            <div style={{"marginBottom": "15px"}}>
                <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>To:</label>
                <select value={routeTo} onChange={lambda (e: ChangeEvent) { routeTo = e.target.value; }}
                    style={{"width": "100%", "padding": "8px", "borderRadius": "4px", "border": "1px solid #ccc", "boxSizing": "border-box"}}>
                    <option value="">Select a place...</option>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                </select>
            </div>
            <button onClick={lambda { findRoute(); }} style={{"width": "100%", "padding": "10px", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "16px", "fontWeight": "bold"}}>Find Route</button>
        </div>

        {error and <div style={{"backgroundColor": "#ffe0e0", "color": "#cc0000", "padding": "15px", "borderRadius": "4px", "marginBottom": "20px"}}>{error}</div>}
        {success and <div style={{"backgroundColor": "#e0ffe0", "color": "#00aa00", "padding": "15px", "borderRadius": "4px", "marginBottom": "20px"}}>{success}</div>}

        {foundRoute and <div style={{"border": "2px solid #0066cc", "padding": "20px", "borderRadius": "8px", "backgroundColor": "#f0f7ff"}}>
            <h2 style={{"marginTop": "0", "color": "#0066cc"}}>Shortest Route Found!</h2>
            <p style={{"fontSize": "18px", "fontWeight": "bold"}}>Total Distance: {foundRoute.total_distance} km</p>
            <div style={{"marginTop": "15px"}}>
                <h3>Route:</h3>
                <ol style={{"paddingLeft": "20px"}}>
                    {[
                        <li key={jid(step.place)} style={{"marginBottom": "8px"}}>
                            {step.place.name} (from start: {step.distance_so_far} km)
                        </li>
                        for step in foundRoute.steps
                    ]}
                </ol>
            </div>
        </div>}
    </div>
}
