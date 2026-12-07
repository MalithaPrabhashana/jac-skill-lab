import from store { Place, add_place, list_places, remove_place, add_road, remove_road, find_shortest_path }

def:pub Home -> JsxPage {
    has places: list[Place] = [],
        new_place: str = "",
        from_place_id: str = "",
        to_place_id: str = "",
        distance_str: str = "",
        error: str = "",
        path_result: list[str] = [],
        path_distance: float = 0.0,
        path_found: bool = False;

    can with entry { load(); }

    async def load {
        places = await list_places();
    }

    async def add_place_click {
        if not new_place.strip() {
            error = "Place name required";
            return;
        }
        result: Place | None = None;
        result = await add_place(new_place);
        if result is None {
            error = "Could not add place (duplicate?)";
            return;
        }
        error = "";
        new_place = "";
        await load();
    }

    async def remove_place_click(place_id: str) {
        ok: bool = False;
        ok = await remove_place(place_id);
        if ok { await load(); }
    }

    async def add_road_click {
        if not from_place_id or not to_place_id or not distance_str.strip() {
            error = "Select places and enter distance";
            return;
        }
        if not distance_str.strip().isdigit() and distance_str.replace(".", "", 1).isdigit() == False {
            error = "Distance must be a number";
            return;
        }
        distance: float = float(distance_str);
        ok: bool = False;
        ok = await add_road(from_place_id, to_place_id, distance);
        if ok {
            error = "";
            distance_str = "";
            from_place_id = "";
            to_place_id = "";
            await load();
        } else {
            error = "Could not add road";
        }
    }

    async def find_path_click {
        if not from_place_id or not to_place_id {
            error = "Select start and end places";
            return;
        }
        path_found = False;
        result: PathResult | None = None;
        result = await find_shortest_path(from_place_id, to_place_id);
        if result is not None and result.found {
            path_result = result.path;
            path_distance = result.distance;
            path_found = True;
            error = "";
        } else {
            error = "No path found between these places";
            path_found = False;
        }
    }

    <div>
        <h1>Trip Planner</h1>

        {error and <div style={{ padding: "10px", backgroundColor: "#fee", color: "#c33", borderRadius: "3px", marginBottom: "15px" }}>{error}</div>}

        <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: "20px" }}>
            <div>
                <h2>Places</h2>
                <div style={{ display: "flex", gap: "10px", marginBottom: "15px" }}>
                    <input placeholder="New place" value={new_place}
                        onChange={lambda (e: ChangeEvent) { new_place = e.target.value; }}
                        style={{ flex: 1, padding: "8px" }}/>
                    <button onClick={lambda { add_place_click(); }} style={{ padding: "8px 15px", cursor: "pointer" }}>Add</button>
                </div>
                <div style={{ border: "1px solid #ddd", borderRadius: "3px", padding: "10px" }}>
                    {[
                        <div key={jid(p)} style={{ padding: "8px", borderBottom: "1px solid #eee", display: "flex", justifyContent: "space-between" }}>
                            <span>{p.name}</span>
                            <button onClick={lambda { remove_place_click(jid(p)); }} style={{ cursor: "pointer", padding: "3px 8px" }}>Remove</button>
                        </div>
                        for p in places
                    ]}
                </div>
            </div>

            <div>
                <h2>Roads</h2>
                <div style={{ marginBottom: "15px" }}>
                    <select value={from_place_id}
                        onChange={lambda (e: ChangeEvent) { from_place_id = e.target.value; }}
                        style={{ width: "100%", padding: "8px", marginBottom: "10px" }}>
                        <option value="">From...</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                    </select>
                    <select value={to_place_id}
                        onChange={lambda (e: ChangeEvent) { to_place_id = e.target.value; }}
                        style={{ width: "100%", padding: "8px", marginBottom: "10px" }}>
                        <option value="">To...</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                    </select>
                    <input placeholder="Distance" value={distance_str} type="number" step="0.1"
                        onChange={lambda (e: ChangeEvent) { distance_str = e.target.value; }}
                        style={{ width: "100%", padding: "8px", marginBottom: "10px" }}/>
                    <button onClick={lambda { add_road_click(); }} style={{ width: "100%", padding: "10px", cursor: "pointer" }}>Add Road</button>
                </div>
            </div>
        </div>

        <div style={{ marginTop: "20px", padding: "15px", backgroundColor: "#f5f5f5", borderRadius: "3px" }}>
            <h2>Find Shortest Path</h2>
            <div style={{ display: "flex", gap: "10px", marginBottom: "15px" }}>
                <select value={from_place_id}
                    onChange={lambda (e: ChangeEvent) { from_place_id = e.target.value; }}
                    style={{ flex: 1, padding: "8px" }}>
                    <option value="">Start...</option>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                </select>
                <select value={to_place_id}
                    onChange={lambda (e: ChangeEvent) { to_place_id = e.target.value; }}
                    style={{ flex: 1, padding: "8px" }}>
                    <option value="">End...</option>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                </select>
                <button onClick={lambda { find_path_click(); }} style={{ padding: "8px 15px", cursor: "pointer" }}>Find Path</button>
            </div>

            {path_found and <div style={{ padding: "10px", backgroundColor: "#efe", borderRadius: "3px" }}>
                <p><strong>Route:</strong> {" → ".join(path_result)}</p>
                <p><strong>Total Distance:</strong> {str(path_distance)}</p>
            </div>}
        </div>
    </div>
}
