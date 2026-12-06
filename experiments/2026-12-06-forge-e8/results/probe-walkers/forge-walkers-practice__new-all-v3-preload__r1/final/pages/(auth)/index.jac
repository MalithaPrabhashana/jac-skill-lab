import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }
import from store { Place, add_place, list_places, add_road, find_shortest_path, PathResult }

def:pub Home -> JsxPage {
    has places: list[Place] = [],
        newPlaceName: str = "",
        fromPlaceId: str = "",
        toPlaceId: str = "",
        distance: str = "",
        newRoadError: str = "",
        path: PathResult | None = None,
        searchError: str = "";

    can with entry { load(); }

    async def load {
        places = await list_places();
    }

    async def addPlace {
        if not newPlaceName.strip() {
            return;
        }
        made: Place | None = None;
        made = await add_place(newPlaceName);
        if made is None { return; }
        newPlaceName = "";
        await load();
    }

    async def addRoad {
        if not fromPlaceId or not toPlaceId or not distance.strip() {
            newRoadError = "Please fill all fields";
            return;
        }
        d: float = 0.0;
        if not distance.strip().replace(".", "", 1).isdigit() {
            newRoadError = "Distance must be a number";
            return;
        }
        d = float(distance);
        if d <= 0.0 {
            newRoadError = "Distance must be positive";
            return;
        }
        ok: bool = False;
        ok = await add_road(fromPlaceId, toPlaceId, d);
        if not ok {
            newRoadError = "Failed to add road";
            return;
        }
        newRoadError = "";
        distance = "";
        fromPlaceId = "";
        toPlaceId = "";
    }

    async def findPath {
        if not fromPlaceId or not toPlaceId {
            searchError = "Please select start and destination";
            path = None;
            return;
        }
        result: PathResult | None = None;
        result = await find_shortest_path(fromPlaceId, toPlaceId);
        if result is None {
            searchError = "No path found between selected places";
            path = None;
            return;
        }
        searchError = "";
        path = result;
    }

    <div style={{ padding: "2rem" }}>
        <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: "2rem", marginBottom: "2rem" }}>
            <div style={{ backgroundColor: "white", padding: "1.5rem", borderRadius: "8px", boxShadow: "0 2px 4px rgba(0,0,0,0.1)" }}>
                <h2 style={{ marginTop: "0", marginBottom: "1rem", color: "#2c3e50" }}>Place</h2>
                <div style={{ display: "flex", gap: "0.5rem" }}>
                    <input placeholder="Place name" value={newPlaceName}
                        onChange={lambda (e: ChangeEvent) { newPlaceName = e.target.value; }}
                        style={{ flex: "1", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem" }}/>
                    <button onClick={lambda { addPlace(); }} style={{ backgroundColor: "#27ae60", color: "white", border: "none", padding: "0.75rem 1.5rem", borderRadius: "4px", cursor: "pointer", fontWeight: "bold" }}>
                        Add
                    </button>
                </div>
            </div>

            <div style={{ backgroundColor: "white", padding: "1.5rem", borderRadius: "8px", boxShadow: "0 2px 4px rgba(0,0,0,0.1)" }}>
                <h2 style={{ marginTop: "0", marginBottom: "1rem", color: "#2c3e50" }}>Road</h2>
                <div style={{ display: "flex", flexDirection: "column", gap: "0.5rem" }}>
                    <select value={fromPlaceId}
                        onChange={lambda (e: ChangeEvent) { fromPlaceId = e.target.value; }}
                        style={{ padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem" }}>
                        <option value="">From...</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                    </select>
                    <select value={toPlaceId}
                        onChange={lambda (e: ChangeEvent) { toPlaceId = e.target.value; }}
                        style={{ padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem" }}>
                        <option value="">To...</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                    </select>
                    <input placeholder="Distance" type="text" value={distance}
                        onChange={lambda (e: ChangeEvent) { distance = e.target.value; }}
                        style={{ padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem" }}/>
                    {newRoadError and <p style={{ color: "#e74c3c", margin: "0.25rem 0", fontSize: "0.9rem" }}>{newRoadError}</p>}
                    <button onClick={lambda { addRoad(); }} style={{ backgroundColor: "#3498db", color: "white", border: "none", padding: "0.75rem", borderRadius: "4px", cursor: "pointer", fontWeight: "bold" }}>
                        Add Road
                    </button>
                </div>
            </div>
        </div>

        <div style={{ backgroundColor: "white", padding: "1.5rem", borderRadius: "8px", boxShadow: "0 2px 4px rgba(0,0,0,0.1)", marginBottom: "2rem" }}>
            <h2 style={{ marginTop: "0", marginBottom: "1rem", color: "#2c3e50" }}>Find Route</h2>
            <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr auto", gap: "1rem", alignItems: "flex-end" }}>
                <select value={fromPlaceId}
                    onChange={lambda (e: ChangeEvent) { fromPlaceId = e.target.value; }}
                    style={{ padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem" }}>
                    <option value="">Start...</option>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                </select>
                <select value={toPlaceId}
                    onChange={lambda (e: ChangeEvent) { toPlaceId = e.target.value; }}
                    style={{ padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem" }}>
                    <option value="">Destination...</option>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                </select>
                <button onClick={lambda { findPath(); }} style={{ backgroundColor: "#9b59b6", color: "white", border: "none", padding: "0.75rem 1.5rem", borderRadius: "4px", cursor: "pointer", fontWeight: "bold" }}>
                    Find Route
                </button>
            </div>
            {searchError and <p style={{ color: "#e74c3c", marginTop: "1rem", marginBottom: "0" }}>{searchError}</p>}
            {path and <div style={{ marginTop: "1rem", backgroundColor: "#ecf0f1", padding: "1rem", borderRadius: "4px" }}>
                <p style={{ margin: "0 0 0.5rem 0", fontWeight: "bold", color: "#2c3e50" }}>Route:</p>
                <p style={{ margin: "0.25rem 0", color: "#34495e" }}>
                    {[path.places[i] + " -> " for i in range(len(path.places) - 1)]}
                    {len(path.places) > 0 and path.places[len(path.places) - 1]}
                </p>
                <p style={{ margin: "0.5rem 0 0 0", fontWeight: "bold", color: "#27ae60" }}>Distance: {path.total_distance} km</p>
            </div>}
        </div>

        <div style={{ backgroundColor: "white", padding: "1.5rem", borderRadius: "8px", boxShadow: "0 2px 4px rgba(0,0,0,0.1)" }}>
            <h2 style={{ marginTop: "0", marginBottom: "1rem", color: "#2c3e50" }}>Your Places ({len(places)})</h2>
            {len(places) == 0 and <p style={{ color: "#7f8c8d", marginBottom: "0" }}>Add a place to get started!</p>}
            {len(places) > 0 and <ul style={{ margin: "0", paddingLeft: "1.5rem" }}>
                {[<li key={jid(p)} style={{ marginBottom: "0.5rem", color: "#34495e" }}>{p.name}</li> for p in places]}
            </ul>}
        </div>
    </div>
}
