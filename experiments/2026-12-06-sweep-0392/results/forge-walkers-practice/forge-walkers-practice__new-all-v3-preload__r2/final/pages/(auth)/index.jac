import from "@jac/runtime" { Link, Outlet, useParams, useNavigate, jacIsLoggedIn, jacLogout }
import from store { Place, RouteResult, add_place, list_places, add_road, remove_place, remove_road, find_shortest_path }

def:pub TripPlannerPage -> JsxPage {
    has places: list[Place] = [],
        new_place_name: str = "",
        from_place: str = "",
        to_place: str = "",
        distance: str = "",
        start_place: str = "",
        end_place: str = "",
        route_path: list[Place] = [],
        route_distance: float = 0.0,
        show_route: bool = False,
        error: str = "";

    can with entry { load(); }

    async def load {
        places = await list_places();
    }

    async def addPlace {
        made: Place | None = None;
        made = await add_place(new_place_name);
        if made is None {
            error = "Place not added";
            return;
        }
        error = "";
        new_place_name = "";
        await load();
    }

    async def addRoad {
        if from_place == "" or to_place == "" or distance == "" {
            error = "Fill all fields";
            return;
        }

        dist: float = 0.0;
        if not distance.strip().isdigit() {
            error = "Distance must be a number";
            return;
        }
        dist = float(distance.strip());

        ok: bool = False;
        ok = await add_road(from_place, to_place, dist);
        if not ok {
            error = "Road not added";
            return;
        }
        error = "";
        from_place = "";
        to_place = "";
        distance = "";
        await load();
    }

    async def deletePlace(id: str) {
        await remove_place(id);
        await load();
    }

    async def deleteRoad(from_id: str, to_id: str) {
        await remove_road(from_id, to_id);
        await load();
    }

    async def findRoute {
        if start_place == "" or end_place == "" {
            error = "Select start and end places";
            return;
        }

        result: RouteResult | None = None;
        result = await find_shortest_path(start_place, end_place);
        if result is None {
            error = "No route found";
            route_path = [];
            route_distance = 0.0;
            show_route = True;
            return;
        }

        error = "";
        route_path = result.path;
        route_distance = result.total_distance;
        show_route = True;
    }

    <div style={{"fontFamily": "sans-serif", "padding": "20px", "maxWidth": "1200px", "margin": "0 auto"}}>
        <div style={{"display": "grid", "gridTemplateColumns": "1fr 1fr", "gap": "30px"}}>
            <div>
                <h2>Places</h2>
                <div style={{"backgroundColor": "#f9f9f9", "padding": "15px", "borderRadius": "8px", "marginBottom": "20px"}}>
                    <input placeholder="New place" value={new_place_name}
                        onChange={lambda (e: ChangeEvent) { new_place_name = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box", "borderRadius": "4px", "border": "1px solid #ddd"}}/>
                    <button onClick={lambda { addPlace(); }}
                        style={{"width": "100%", "padding": "8px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                        Add Place
                    </button>
                </div>

                <ul style={{"listStyle": "none", "padding": "0"}}>
                    {[
                        <li key={jid(p)} style={{"padding": "10px", "backgroundColor": "#f0f0f0", "marginBottom": "8px", "borderRadius": "4px", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                            <span>{p.name}</span>
                            <button onClick={lambda { deletePlace(jid(p)); }}
                                style={{"backgroundColor": "#f44336", "color": "white", "border": "none", "padding": "5px 10px", "borderRadius": "4px", "cursor": "pointer"}}>
                                Delete
                            </button>
                        </li>
                        for p in places
                    ]}
                </ul>
            </div>

            <div>
                <h2>Roads</h2>
                <div style={{"backgroundColor": "#f9f9f9", "padding": "15px", "borderRadius": "8px", "marginBottom": "20px"}}>
                    <select value={from_place}
                        onChange={lambda (e: ChangeEvent) { from_place = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "borderRadius": "4px", "border": "1px solid #ddd"}}>
                        <option value="">From place</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                    </select>

                    <select value={to_place}
                        onChange={lambda (e: ChangeEvent) { to_place = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "borderRadius": "4px", "border": "1px solid #ddd"}}>
                        <option value="">To place</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                    </select>

                    <input placeholder="Distance (km)" value={distance}
                        onChange={lambda (e: ChangeEvent) { distance = e.target.value; }}
                        type="number"
                        style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box", "borderRadius": "4px", "border": "1px solid #ddd"}}/>

                    <button onClick={lambda { addRoad(); }}
                        style={{"width": "100%", "padding": "8px", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                        Add Road
                    </button>
                </div>
            </div>
        </div>

        <div style={{"marginTop": "30px"}}>
            <h2>Find Shortest Route</h2>
            <div style={{"backgroundColor": "#f9f9f9", "padding": "15px", "borderRadius": "8px", "marginBottom": "20px"}}>
                <select value={start_place}
                    onChange={lambda (e: ChangeEvent) { start_place = e.target.value; }}
                    style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "borderRadius": "4px", "border": "1px solid #ddd"}}>
                    <option value="">Start place</option>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                </select>

                <select value={end_place}
                    onChange={lambda (e: ChangeEvent) { end_place = e.target.value; }}
                    style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "borderRadius": "4px", "border": "1px solid #ddd"}}>
                    <option value="">End place</option>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                </select>

                <button onClick={lambda { findRoute(); }}
                    style={{"width": "100%", "padding": "10px", "backgroundColor": "#FF9800", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "16px"}}>
                    Find Route
                </button>
            </div>

            {error and <p style={{"color": "red"}}>{error}</p>}

            {show_route and (
                <div>
                    {len(route_path) > 0 and (
                        <div style={{"backgroundColor": "#e8f5e9", "padding": "20px", "borderRadius": "8px"}}>
                            <h3>Route Found!</h3>
                            <p style={{"fontSize": "18px", "marginBottom": "15px"}}>
                                <strong>Total Distance: {route_distance} km</strong>
                            </p>
                            <div style={{"backgroundColor": "white", "padding": "15px", "borderRadius": "4px"}}>
                                {[
                                    <div key={jid(route_path[i])} style={{"padding": "10px", "borderBottom": "1px solid #ddd"}}>
                                        <span style={{"fontWeight": "bold"}}>{i + 1}. {route_path[i].name}</span>
                                    </div>
                                    for i in range(len(route_path))
                                ]}
                            </div>
                        </div>
                    )}
                    {len(route_path) == 0 and (
                        <div style={{"backgroundColor": "#ffebee", "padding": "20px", "borderRadius": "8px"}}>
                            <p><strong>No route available between these places</strong></p>
                        </div>
                    )}
                </div>
            )}
        </div>
    </div>
}
