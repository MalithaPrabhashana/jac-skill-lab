import from "@jac/runtime" { Link, Outlet, useNavigate }
import from store {
    Place, add_place, list_places, remove_place,
    add_road, list_roads, get_place, find_shortest_path
}

def:pub HomePage -> JsxPage {
    has places: list[Place] = [],
        roads: list[tuple[str, str, float, str]] = [],
        new_place: str = "",
        from_place: str = "",
        to_place: str = "",
        distance: str = "",
        route_from: str = "",
        route_to: str = "",
        route: list[str] | None = None,
        total_distance: float = 0.0,
        error: str = "",
        add_road_error: str = "";

    can with entry { load(); }

    async def load {
        places = await list_places();
        roads = await list_roads();
    }

    async def add_place_clicked {
        if not new_place.strip() {
            error = "Place name required";
            return;
        }
        made: Place | None = None;
        made = await add_place(new_place);
        if made is None {
            error = "Place already exists or is empty";
            return;
        }
        error = "";
        new_place = "";
        await load();
    }

    async def remove_place_clicked(place_id: str) {
        ok: bool = False;
        ok = await remove_place(place_id);
        if ok {
            await load();
        }
    }

    async def add_road_clicked {
        if not from_place or not to_place or not distance.strip() {
            add_road_error = "Select places and enter distance";
            return;
        }

        dist_str = distance.strip();
        if not (dist_str.isdigit() or (dist_str.count(".") == 1 and dist_str.replace(".", "").isdigit())) {
            add_road_error = "Distance must be a number";
            return;
        }

        dist: float = float(dist_str);
        if dist <= 0 {
            add_road_error = "Distance must be positive";
            return;
        }

        ok: bool = False;
        ok = await add_road(from_place, to_place, dist);
        if not ok {
            add_road_error = "Could not add road (may already exist)";
            return;
        }

        add_road_error = "";
        distance = "";
        from_place = "";
        to_place = "";
        await load();
    }

    async def find_path {
        if not route_from or not route_to {
            error = "Select start and destination";
            return;
        }

        result: tuple[list[str], float] | None = None;
        result = await find_shortest_path(route_from, route_to);

        if result is None {
            error = "No route found between these places";
            route = None;
            return;
        }

        route = result[0];
        total_distance = result[1];
        error = "";
    }

    <div>
        <h1>Trip Planner</h1>

        <div style={{"display": "grid", "gridTemplateColumns": "1fr 1fr", "gap": "30px", "marginBottom": "30px"}}>
            <section>
                <h2>Places</h2>
                <div style={{"display": "flex", "gap": "5px", "marginBottom": "15px"}}>
                    <input placeholder="New place" value={new_place}
                        onChange={lambda (e: ChangeEvent) { new_place = e.target.value; }}
                        onKeyDown={lambda (e: KeyboardEvent) { if e.key == "Enter" { add_place_clicked(); } }}
                        style={{"flex": "1", "padding": "8px"}}/>
                    <button onClick={lambda { add_place_clicked(); }} style={{"padding": "8px 16px", "cursor": "pointer"}}>Add</button>
                </div>
                {error and <p style={{"color": "red", "fontSize": "14px"}}>{error}</p>}

                <ul style={{"listStyle": "none", "padding": "0", "margin": "0"}}>
                    {[
                        <li key={jid(p)} style={{"padding": "8px", "borderBottom": "1px solid #eee", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                            <span>{p.name}</span>
                            <button onClick={lambda { remove_place_clicked(jid(p)); }} style={{"padding": "4px 8px", "cursor": "pointer", "fontSize": "12px"}}>Remove</button>
                        </li>
                        for p in places
                    ]}
                </ul>
            </section>

            <section>
                <h2>Roads</h2>
                <div style={{"display": "flex", "flexDirection": "column", "gap": "10px", "marginBottom": "15px"}}>
                    <select value={from_place}
                        onChange={lambda (e: ChangeEvent) { from_place = e.target.value; }}
                        style={{"padding": "8px"}}>
                        <option value="">From...</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                    </select>
                    <select value={to_place}
                        onChange={lambda (e: ChangeEvent) { to_place = e.target.value; }}
                        style={{"padding": "8px"}}>
                        <option value="">To...</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                    </select>
                    <input placeholder="Distance" value={distance} type="number" step="0.1" min="0"
                        onChange={lambda (e: ChangeEvent) { distance = e.target.value; }}
                        onKeyDown={lambda (e: KeyboardEvent) { if e.key == "Enter" { add_road_clicked(); } }}
                        style={{"padding": "8px"}}/>
                    <button onClick={lambda { add_road_clicked(); }} style={{"padding": "8px", "cursor": "pointer"}}>Add Road</button>
                </div>
                {add_road_error and <p style={{"color": "red", "fontSize": "14px"}}>{add_road_error}</p>}

                <ul style={{"listStyle": "none", "padding": "0", "margin": "0"}}>
                    {[
                        <li key={f"{r[0]}-{r[1]}"} style={{"padding": "8px", "borderBottom": "1px solid #eee"}}>
                            {r[3]} ({r[2]} km)
                        </li>
                        for r in roads
                    ]}
                </ul>
            </section>
        </div>

        <section style={{"backgroundColor": "#f5f5f5", "padding": "20px", "borderRadius": "8px"}}>
            <h2>Find Route</h2>
            <div style={{"display": "flex", "gap": "10px", "marginBottom": "15px", "flexWrap": "wrap"}}>
                <select value={route_from}
                    onChange={lambda (e: ChangeEvent) { route_from = e.target.value; }}
                    style={{"padding": "8px", "flex": "1", "minWidth": "150px"}}>
                    <option value="">Start...</option>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                </select>
                <select value={route_to}
                    onChange={lambda (e: ChangeEvent) { route_to = e.target.value; }}
                    style={{"padding": "8px", "flex": "1", "minWidth": "150px"}}>
                    <option value="">Destination...</option>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                </select>
                <button onClick={lambda { find_path(); }} style={{"padding": "8px 20px", "cursor": "pointer", "fontWeight": "bold"}}>Find Route</button>
            </div>

            {route and <div style={{"backgroundColor": "white", "padding": "15px", "borderRadius": "4px", "border": "2px solid #4CAF50"}}>
                <h3 style={{"margin": "0 0 10px 0", "color": "#4CAF50"}}>Shortest Route Found</h3>
                <p style={{"margin": "0 0 15px 0"}}><strong>Total Distance:</strong> {total_distance} km</p>
                <p style={{"margin": "0 0 10px 0"}}><strong>Route:</strong></p>
                <ol style={{"margin": "0", "paddingLeft": "20px"}}>
                    {[<li key={stop} style={{"padding": "4px 0"}}>{stop}</li> for stop in route]}
                </ol>
            </div>}
        </section>
    </div>
}
