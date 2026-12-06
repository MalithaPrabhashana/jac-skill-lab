import from "@jac/runtime" { useLocation }
import from store { Place, add_place, list_places, add_road, get_shortest_path, remove_place }

def:pub HomePage -> JsxPage {
    has places: list[Place] = [],
        new_place_name: str = "",
        from_place_id: str = "",
        to_place_id: str = "",
        road_distance: str = "",
        start_place_id: str = "",
        end_place_id: str = "",
        route_stops: list[str] = [],
        route_distance: float = 0.0,
        route_found: bool = False,
        error_message: str = "",
        add_place_error: str = "";

    loc = useLocation();

    can with [loc.pathname] entry { load(); }

    async def load {
        places = await list_places();
        route_found = False;
        error_message = "";
    }

    async def addPlace {
        if not new_place_name.strip() {
            add_place_error = "Place name cannot be empty";
            return;
        }
        result: Place | None = None;
        result = await add_place(new_place_name);
        if result is None {
            add_place_error = "Failed to add place";
            return;
        }
        add_place_error = "";
        new_place_name = "";
        await load();
    }

    async def addRoad {
        if from_place_id == "" or to_place_id == "" {
            error_message = "Select both places";
            return;
        }
        if from_place_id == to_place_id {
            error_message = "Cannot connect a place to itself";
            return;
        }

        dist: float = 0.0;
        if not road_distance.strip().isdigit() {
            error_message = "Distance must be a positive number";
            return;
        }
        dist = float(road_distance.strip());

        ok: bool = False;
        ok = await add_road(from_place_id, to_place_id, dist);
        if not ok {
            error_message = "Failed to add road (road may already exist)";
            return;
        }
        error_message = "";
        from_place_id = "";
        to_place_id = "";
        road_distance = "";
        await load();
    }

    async def findRoute {
        if start_place_id == "" or end_place_id == "" {
            error_message = "Select start and destination";
            return;
        }
        if start_place_id == end_place_id {
            error_message = "Start and destination must be different";
            return;
        }

        result = await get_shortest_path(start_place_id, end_place_id);
        if not result.found {
            error_message = "No route found between these places";
            route_found = False;
            return;
        }

        route_stops = result.stops;
        route_distance = result.total_distance;
        route_found = True;
        error_message = "";
    }

    <div style={{"display": "grid", "gridTemplateColumns": "1fr 1fr", "gap": "2rem"}}>
        <div style={{"borderRight": "1px solid #ccc", "paddingRight": "1.5rem"}}>
            <h2>Add Places</h2>
            <div style={{"marginBottom": "1rem"}}>
                <input
                    placeholder="Place name"
                    value={new_place_name}
                    onChange={lambda (e: ChangeEvent) { new_place_name = e.target.value; }}
                    onKeyPress={lambda (e: KeyboardEvent) { if e.key == "Enter" { addPlace(); } }}
                    style={{"width": "100%", "padding": "0.5rem", "marginBottom": "0.5rem", "boxSizing": "border-box"}}
                />
                <button onClick={lambda { addPlace(); }} style={{"width": "100%", "padding": "0.5rem", "cursor": "pointer"}}>
                    Add Place
                </button>
                {add_place_error and <p style={{"color": "red", "fontSize": "0.9rem"}}>{add_place_error}</p>}
            </div>

            <h3>Places</h3>
            <div style={{"listStyle": "none", "padding": "0"}}>
                {[
                    <div key={jid(p)} style={{"padding": "0.5rem", "backgroundColor": "#f5f5f5", "marginBottom": "0.5rem", "borderRadius": "4px", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                        <span>{p.name}</span>
                    </div>
                    for p in places
                ]}
            </div>

            <h2 style={{"marginTop": "2rem"}}>Add Roads</h2>
            <div style={{"marginBottom": "1rem"}}>
                <label style={{"display": "block", "marginBottom": "0.5rem", "fontSize": "0.9rem"}}>From:</label>
                <select
                    value={from_place_id}
                    onChange={lambda (e: ChangeEvent) { from_place_id = e.target.value; }}
                    style={{"width": "100%", "padding": "0.5rem", "marginBottom": "0.5rem", "boxSizing": "border-box"}}
                >
                    <option value="">-- Select place --</option>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                </select>

                <label style={{"display": "block", "marginBottom": "0.5rem", "fontSize": "0.9rem"}}>To:</label>
                <select
                    value={to_place_id}
                    onChange={lambda (e: ChangeEvent) { to_place_id = e.target.value; }}
                    style={{"width": "100%", "padding": "0.5rem", "marginBottom": "0.5rem", "boxSizing": "border-box"}}
                >
                    <option value="">-- Select place --</option>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                </select>

                <label style={{"display": "block", "marginBottom": "0.5rem", "fontSize": "0.9rem"}}>Distance:</label>
                <input
                    type="number"
                    placeholder="Distance (km)"
                    value={road_distance}
                    onChange={lambda (e: ChangeEvent) { road_distance = e.target.value; }}
                    style={{"width": "100%", "padding": "0.5rem", "marginBottom": "0.5rem", "boxSizing": "border-box"}}
                />
                <button onClick={lambda { addRoad(); }} style={{"width": "100%", "padding": "0.5rem", "cursor": "pointer"}}>
                    Add Road
                </button>
            </div>
        </div>

        <div>
            <h2>Find Route</h2>
            <div style={{"marginBottom": "1rem"}}>
                <label style={{"display": "block", "marginBottom": "0.5rem", "fontSize": "0.9rem"}}>Start:</label>
                <select
                    value={start_place_id}
                    onChange={lambda (e: ChangeEvent) { start_place_id = e.target.value; }}
                    style={{"width": "100%", "padding": "0.5rem", "marginBottom": "0.5rem", "boxSizing": "border-box"}}
                >
                    <option value="">-- Select start --</option>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                </select>

                <label style={{"display": "block", "marginBottom": "0.5rem", "fontSize": "0.9rem"}}>Destination:</label>
                <select
                    value={end_place_id}
                    onChange={lambda (e: ChangeEvent) { end_place_id = e.target.value; }}
                    style={{"width": "100%", "padding": "0.5rem", "marginBottom": "0.5rem", "boxSizing": "border-box"}}
                >
                    <option value="">-- Select destination --</option>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                </select>

                <button onClick={lambda { findRoute(); }} style={{"width": "100%", "padding": "0.5rem", "cursor": "pointer"}}>
                    Find Shortest Route
                </button>
            </div>

            {error_message and <p style={{"color": "red"}}>{error_message}</p>}

            {route_found and
                <div style={{"backgroundColor": "#e8f5e9", "padding": "1rem", "borderRadius": "8px", "borderLeft": "4px solid #4caf50"}}>
                    <h3 style={{"marginTop": "0", "color": "#2e7d32"}}>✓ Route Found</h3>
                    <p style={{"marginBottom": "0.5rem"}}><strong>Distance:</strong> {str(route_distance)} km</p>
                    <p style={{"marginBottom": "1rem"}}><strong>Stops:</strong></p>
                    <ol>
                        {[<li key={idx}>{route_stops[idx]}</li> for idx in range(len(route_stops))]}
                    </ol>
                </div>
            }
        </div>
    </div>
}
