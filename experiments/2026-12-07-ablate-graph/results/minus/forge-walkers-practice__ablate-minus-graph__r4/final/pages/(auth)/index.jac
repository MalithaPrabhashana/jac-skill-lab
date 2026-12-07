import from "@jac/runtime" { Link }
import from store { add_place, list_places, add_road, get_roads, find_shortest_path, Place }

def:pub Home -> JsxPage {
    has places: list[Place] = [],
        roads: list[dict[str, any]] = [],
        newPlaceName: str = "",
        startPlace: str = "",
        endPlace: str = "",
        result: dict[str, any] | None = None,
        roadFrom: str = "",
        roadTo: str = "",
        roadDist: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        places = await list_places();
        roads = await get_roads();
    }

    async def addPlace {
        if not newPlaceName.strip() {
            error = "Place name cannot be empty";
            return;
        }
        p: Place | None = None;
        p = await add_place(newPlaceName);
        if p is None {
            error = "Failed to add place (may already exist)";
            return;
        }
        error = "";
        newPlaceName = "";
        await load();
    }

    async def addRoad {
        if not roadFrom or not roadTo or not roadDist {
            error = "All fields required";
            return;
        }
        dist_float: float = 0.0;
        s: str = roadDist.strip();
        if s.isdigit() {
            dist_float = float(s);
        } else {
            error = "Distance must be a number";
            return;
        }
        if dist_float <= 0 {
            error = "Distance must be positive";
            return;
        }
        ok: bool = False;
        ok = await add_road(roadFrom, roadTo, dist_float);
        if not ok {
            error = "Failed to add road";
            return;
        }
        error = "";
        roadFrom = "";
        roadTo = "";
        roadDist = "";
        await load();
    }

    async def findPath {
        if not startPlace or not endPlace {
            error = "Select both start and end";
            return;
        }
        res: dict[str, any] | None = None;
        res = await find_shortest_path(startPlace, endPlace);
        if res is None or not res["success"] {
            error = "No path found";
            result = None;
            return;
        }
        error = "";
        result = res;
    }

    <div style={{ "fontFamily": "sans-serif" }}>
        <div style={{ "display": "flex", "gap": "30px" }}>
            <div style={{ "flex": "1" }}>
                <h3>Add Place</h3>
                <input placeholder="Place name" value={newPlaceName}
                    onChange={lambda (e: ChangeEvent) { newPlaceName = e.target.value; }}
                    style={{ "padding": "8px", "marginRight": "10px" }}/>
                <button onClick={lambda { addPlace(); }} style={{ "padding": "8px" }}>Add</button>
                
                <h3>Places</h3>
                <ul style={{ "listStyle": "none", "padding": "0" }}>
                    {[
                        <li key={jid(p)} style={{ "padding": "5px", "backgroundColor": "#f0f0f0", "marginBottom": "5px" }}>
                            {p.name}
                        </li>
                        for p in places
                    ]}
                </ul>
            </div>

            <div style={{ "flex": "1" }}>
                <h3>Add Road</h3>
                <select value={roadFrom}
                    onChange={lambda (e: ChangeEvent) { roadFrom = e.target.value; }}
                    style={{ "padding": "8px", "marginRight": "10px", "marginBottom": "10px" }}>
                    <option value="">From</option>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                </select>
                <select value={roadTo}
                    onChange={lambda (e: ChangeEvent) { roadTo = e.target.value; }}
                    style={{ "padding": "8px", "marginRight": "10px", "marginBottom": "10px" }}>
                    <option value="">To</option>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                </select>
                <input placeholder="Distance" value={roadDist}
                    onChange={lambda (e: ChangeEvent) { roadDist = e.target.value; }}
                    style={{ "padding": "8px", "marginRight": "10px", "marginBottom": "10px" }}/>
                <button onClick={lambda { addRoad(); }} style={{ "padding": "8px" }}>Add Road</button>

                <h3>Roads</h3>
                <ul style={{ "listStyle": "none", "padding": "0" }}>
                    {[
                        <li key={road["from_id"] + road["to_id"]} style={{ "padding": "5px", "backgroundColor": "#e8f4f8", "marginBottom": "5px" }}>
                            {road["from_id"] + " → " + road["to_id"] + " (" + str(road["distance"]) + ")"}
                        </li>
                        for road in roads
                    ]}
                </ul>
            </div>
        </div>

        <div style={{ "marginTop": "30px", "borderTop": "1px solid #ccc", "paddingTop": "20px" }}>
            <h3>Find Shortest Path</h3>
            <select value={startPlace}
                onChange={lambda (e: ChangeEvent) { startPlace = e.target.value; }}
                style={{ "padding": "8px", "marginRight": "10px", "marginBottom": "10px" }}>
                <option value="">Start</option>
                {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
            </select>
            <select value={endPlace}
                onChange={lambda (e: ChangeEvent) { endPlace = e.target.value; }}
                style={{ "padding": "8px", "marginRight": "10px", "marginBottom": "10px" }}>
                <option value="">End</option>
                {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
            </select>
            <button onClick={lambda { findPath(); }} style={{ "padding": "8px" }}>Find Path</button>
            
            {error and <p style={{ "color": "red" }}>{error}</p>}
            
            {result and result["success"] and <div style={{ "marginTop": "20px", "padding": "15px", "backgroundColor": "#d4edda", "borderRadius": "4px" }}>
                <h4>Shortest Path</h4>
                <p><strong>Route:</strong> {" → ".join(result["path"])}</p>
                <p><strong>Total Distance:</strong> {result["distance"]}</p>
            </div>}
        </div>
    </div>
}
