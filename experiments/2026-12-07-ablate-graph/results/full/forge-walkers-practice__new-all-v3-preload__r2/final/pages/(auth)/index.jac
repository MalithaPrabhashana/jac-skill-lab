import from "@jac/runtime" { Link }
import from store {
    Place, RoadInfo, add_place, list_places, remove_place,
    add_road, remove_road, list_roads,
    get_place, find_shortest_path
}

def:pub index -> JsxPage {
    has places: list[Place] = [],
        roads: list[RoadInfo] = [],
        placeNames: dict[str, str] = {},
        newPlaceName: str = "",
        startPlaceId: str = "",
        endPlaceId: str = "",
        pathResult: tuple[list[str], float] | None = None,
        pathError: str = "",
        newRoadFrom: str = "",
        newRoadTo: str = "",
        newRoadDist: str = "";

    can with entry { load(); }

    async def load {
        places = await list_places();
        roads = await list_roads();
        placeNames = {};
        for p in places {
            placeNames[jid(p)] = p.name;
        }
    }

    async def addPlace {
        if not newPlaceName.strip() { return; }
        added: Place | None = None;
        added = await add_place(newPlaceName);
        if added is None { return; }
        newPlaceName = "";
        await load();
    }

    async def deletePlace(placeId: str) {
        await remove_place(placeId);
        await load();
    }

    async def addRoad {
        if not newRoadFrom or not newRoadTo or not newRoadDist.strip() { return; }
        distance: float = 0.0;
        if not newRoadDist.strip().isdigit() and not "." in newRoadDist { return; }
        distance = float(newRoadDist);
        ok: bool = False;
        ok = await add_road(newRoadFrom, newRoadTo, distance);
        if not ok { return; }
        newRoadFrom = "";
        newRoadTo = "";
        newRoadDist = "";
        await load();
    }

    async def deleteRoad(fromId: str, toId: str) {
        await remove_road(fromId, toId);
        await load();
    }

    async def findPath {
        pathError = "";
        pathResult = None;
        if not startPlaceId or not endPlaceId {
            pathError = "Select both start and end places";
            return;
        }
        result: tuple[list[str], float] | None = None;
        result = await find_shortest_path(startPlaceId, endPlaceId);
        if result is None {
            pathError = "No path found between these places";
            return;
        }
        pathResult = result;
    }

    <div style={dict(padding="2rem", maxWidth="1200px", margin="0 auto")}>
        <h1 style={dict(color="#333", marginBottom="2rem")}>🗺️ Trip Planner</h1>

        <div style={dict(display="grid", gridTemplateColumns="1fr 1fr", gap="2rem", marginBottom="2rem")}>
            <div style={dict(backgroundColor="#f9f9f9", padding="1.5rem", borderRadius="8px")}>
                <h2 style={dict(color="#333", marginBottom="1rem")}>📍 Places</h2>
                <div style={dict(display="flex", gap="0.5rem", marginBottom="1rem")}>
                    <input
                        placeholder="New place name"
                        value={newPlaceName}
                        onChange={lambda (e: ChangeEvent) { newPlaceName = e.target.value; }}
                        onKeyPress={lambda (e: KeyboardEvent) {
                            if e.key == "Enter" { addPlace(); }
                        }}
                        style={dict(flex="1", padding="0.5rem", border="1px solid #ddd", borderRadius="4px")}
                    />
                    <button onClick={lambda { addPlace(); }} style={dict(padding="0.5rem 1rem", backgroundColor="#4CAF50", color="white", border="none", borderRadius="4px", cursor="pointer")}>
                        Add
                    </button>
                </div>
                <ul style={dict(listStyle="none", padding="0", margin="0")}>
                    {[
                        <li key={jid(p)} style={dict(padding="0.75rem", backgroundColor="white", marginBottom="0.5rem", borderRadius="4px", display="flex", justifyContent="space-between", alignItems="center")}>
                            <span>{p.name}</span>
                            <button onClick={lambda { deletePlace(jid(p)); }} style={dict(padding="0.25rem 0.5rem", backgroundColor="#ff6b6b", color="white", border="none", borderRadius="4px", cursor="pointer", fontSize="0.9rem")}>
                                Delete
                            </button>
                        </li>
                        for p in places
                    ]}
                </ul>
                {len(places) == 0 and <p style={dict(color="#999", fontStyle="italic")}>No places yet</p>}
            </div>

            <div style={dict(backgroundColor="#f9f9f9", padding="1.5rem", borderRadius="8px")}>
                <h2 style={dict(color="#333", marginBottom="1rem")}>🛣️ Roads</h2>
                <div style={dict(display="flex", flexDirection="column", gap="0.5rem", marginBottom="1rem")}>
                    <select value={newRoadFrom} onChange={lambda (e: ChangeEvent) { newRoadFrom = e.target.value; }} style={dict(padding="0.5rem", border="1px solid #ddd", borderRadius="4px")}>
                        <option value="">From...</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                    </select>
                    <select value={newRoadTo} onChange={lambda (e: ChangeEvent) { newRoadTo = e.target.value; }} style={dict(padding="0.5rem", border="1px solid #ddd", borderRadius="4px")}>
                        <option value="">To...</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                    </select>
                    <div style={dict(display="flex", gap="0.5rem")}>
                        <input
                            placeholder="Distance"
                            type="number"
                            value={newRoadDist}
                            onChange={lambda (e: ChangeEvent) { newRoadDist = e.target.value; }}
                            style={dict(flex="1", padding="0.5rem", border="1px solid #ddd", borderRadius="4px")}
                        />
                        <button onClick={lambda { addRoad(); }} style={dict(padding="0.5rem 1rem", backgroundColor="#4CAF50", color="white", border="none", borderRadius="4px", cursor="pointer")}>
                            Add
                        </button>
                    </div>
                </div>
                <ul style={dict(listStyle="none", padding="0", margin="0")}>
                    {[
                        <li key={r.from_id + "-" + r.to_id} style={dict(padding="0.75rem", backgroundColor="white", marginBottom="0.5rem", borderRadius="4px", display="flex", justifyContent="space-between", alignItems="center")}>
                            <span>{(r.from_id in placeNames and placeNames[r.from_id]) or "?"} → {(r.to_id in placeNames and placeNames[r.to_id]) or "?"} ({r.distance} km)</span>
                            <button onClick={lambda { deleteRoad(r.from_id, r.to_id); }} style={dict(padding="0.25rem 0.5rem", backgroundColor="#ff6b6b", color="white", border="none", borderRadius="4px", cursor="pointer", fontSize="0.9rem")}>
                                Delete
                            </button>
                        </li>
                        for r in roads
                    ]}
                </ul>
                {len(roads) == 0 and <p style={dict(color="#999", fontStyle="italic")}>No roads yet</p>}
            </div>
        </div>

        <div style={dict(backgroundColor="#f9f9f9", padding="1.5rem", borderRadius="8px")}>
            <h2 style={dict(color="#333", marginBottom="1rem")}>🚗 Find Route</h2>
            <div style={dict(display="grid", gridTemplateColumns="1fr 1fr auto", gap="1rem", marginBottom="1rem", alignItems="flex-end")}>
                <div>
                    <label style={dict(display="block", marginBottom="0.5rem", color="#555", fontSize="0.9rem")}>From:</label>
                    <select value={startPlaceId} onChange={lambda (e: ChangeEvent) { startPlaceId = e.target.value; }} style={dict(width="100%", padding="0.5rem", border="1px solid #ddd", borderRadius="4px")}>
                        <option value="">Select start...</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                    </select>
                </div>
                <div>
                    <label style={dict(display="block", marginBottom="0.5rem", color="#555", fontSize="0.9rem")}>To:</label>
                    <select value={endPlaceId} onChange={lambda (e: ChangeEvent) { endPlaceId = e.target.value; }} style={dict(width="100%", padding="0.5rem", border="1px solid #ddd", borderRadius="4px")}>
                        <option value="">Select end...</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                    </select>
                </div>
                <button onClick={lambda { findPath(); }} style={dict(padding="0.5rem 1.5rem", backgroundColor="#2196F3", color="white", border="none", borderRadius="4px", cursor="pointer", fontWeight="bold")}>
                    Find Route
                </button>
            </div>

            {pathError and <p style={dict(color="#ff6b6b", padding="1rem", backgroundColor="#ffe0e0", borderRadius="4px", marginBottom="1rem")}>{pathError}</p>}

            {pathResult and
                <div style={dict(backgroundColor="white", padding="1.5rem", borderRadius="8px", border="2px solid #2196F3")}>
                    <h3 style={dict(color="#2196F3", marginBottom="1rem")}>✅ Shortest Route Found!</h3>
                    <p style={dict(fontSize="1.2rem", fontWeight="bold", marginBottom="1rem", color="#333")}>Total Distance: {pathResult[1]} km</p>
                    <div style={dict(padding="1rem", backgroundColor="#e3f2fd", borderRadius="4px", overflowX="auto")}>
                        {str([(pid in placeNames and placeNames[pid]) or "?" for pid in pathResult[0]])}
                    </div>
                </div>
            }
        </div>
    </div>
}
