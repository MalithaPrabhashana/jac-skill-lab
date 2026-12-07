import from "@jac/runtime" { useNavigate }
import from store { Place, add_place, list_places, add_road, get_route_info, remove_place }

def:pub PlannerPage -> JsxPage {
    has places: list[Place] = [],
        newPlaceName: str = "",
        fromPlaceId: str = "",
        toPlaceId: str = "",
        roadDistance: str = "",
        startPlaceId: str = "",
        endPlaceId: str = "",
        routeInfo: dict[str, any] | None = None,
        error: str = "",
        success: str = "";

    can with entry { load(); }

    async def load {
        places = await list_places();
    }

    async def addPlace {
        if not newPlaceName.strip() {
            error = "Place name cannot be empty";
            return;
        }
        made: Place | None = None;
        made = await add_place(newPlaceName);
        if made is None {
            error = "Failed to add place";
            return;
        }
        error = "";
        success = "Place added!";
        newPlaceName = "";
        await load();
        setTimeout(lambda { success = ""; }, 2000);
    }

    async def addRoad {
        if not fromPlaceId or not toPlaceId {
            error = "Select both places";
            return;
        }
        if not roadDistance.strip() {
            error = "Enter a distance";
            return;
        }
        if not roadDistance.strip().replace(".", "").isdigit() {
            error = "Distance must be a number";
            return;
        }
        distance: float = float(roadDistance.strip());
        if distance <= 0 {
            error = "Distance must be positive";
            return;
        }
        ok: bool = await add_road(fromPlaceId, toPlaceId, distance);
        if not ok {
            error = "Failed to add road";
            return;
        }
        error = "";
        success = "Road added!";
        fromPlaceId = "";
        toPlaceId = "";
        roadDistance = "";
        routeInfo = None;
        setTimeout(lambda { success = ""; }, 2000);
    }

    async def findRoute {
        if not startPlaceId or not endPlaceId {
            error = "Select start and end places";
            return;
        }
        routeInfo = await get_route_info(startPlaceId, endPlaceId);
        if routeInfo is None {
            error = "No route found";
            return;
        }
        error = "";
    }

    async def deletePlace(placeId: str) {
        ok: bool = await remove_place(placeId);
        if ok {
            await load();
            routeInfo = None;
        }
    }

    <div>
        <h1>Trip Planner</h1>

        {success and <div style={{"backgroundColor": "#d4edda", "color": "#155724", "padding": "12px", "borderRadius": "4px", "marginBottom": "20px"}}>
            ✓ {success}
        </div>}

        {error and <div style={{"backgroundColor": "#f8d7da", "color": "#721c24", "padding": "12px", "borderRadius": "4px", "marginBottom": "20px"}}>
            ✗ {error}
        </div>}

        <div style={{"display": "grid", "gridTemplateColumns": "1fr 1fr", "gap": "20px"}}>
            <div style={{"border": "1px solid #ddd", "borderRadius": "8px", "padding": "15px"}}>
                <h2>Places</h2>
                <div style={{"marginBottom": "15px"}}>
                    <input placeholder="New place name" value={newPlaceName}
                        onChange={lambda (e: ChangeEvent) { newPlaceName = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "boxSizing": "border-box", "marginBottom": "8px", "border": "1px solid #ccc", "borderRadius": "4px"}}/>
                    <button onClick={lambda { addPlace(); }} style={{"width": "100%", "padding": "8px", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                        Add Place
                    </button>
                </div>
                <div style={{"maxHeight": "300px", "overflowY": "auto"}}>
                    {len(places) == 0 and <p style={{"color": "#666"}}>No places yet</p>}
                    {[
                        <div key={jid(p)} style={{"padding": "8px", "borderBottom": "1px solid #eee", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                            <span>{p.name}</span>
                            <button onClick={lambda { deletePlace(jid(p)); }} style={{"fontSize": "12px", "padding": "4px 8px", "backgroundColor": "#dc3545", "color": "white", "border": "none", "borderRadius": "3px", "cursor": "pointer"}}>
                                Delete
                            </button>
                        </div>
                        for p in places
                    ]}
                </div>
            </div>

            <div style={{"border": "1px solid #ddd", "borderRadius": "8px", "padding": "15px"}}>
                <h2>Roads</h2>
                <div style={{"marginBottom": "15px"}}>
                    <label style={{"display": "block", "marginBottom": "5px", "fontSize": "12px"}}>From</label>
                    <select value={fromPlaceId} onChange={lambda (e: ChangeEvent) { fromPlaceId = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "boxSizing": "border-box", "marginBottom": "8px", "border": "1px solid #ccc", "borderRadius": "4px"}}>
                        <option value="">Select a place</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                    </select>
                    <label style={{"display": "block", "marginBottom": "5px", "fontSize": "12px"}}>To</label>
                    <select value={toPlaceId} onChange={lambda (e: ChangeEvent) { toPlaceId = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "boxSizing": "border-box", "marginBottom": "8px", "border": "1px solid #ccc", "borderRadius": "4px"}}>
                        <option value="">Select a place</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                    </select>
                    <label style={{"display": "block", "marginBottom": "5px", "fontSize": "12px"}}>Distance</label>
                    <input placeholder="Distance" value={roadDistance} type="number" step="0.1" min="0.1"
                        onChange={lambda (e: ChangeEvent) { roadDistance = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "boxSizing": "border-box", "marginBottom": "8px", "border": "1px solid #ccc", "borderRadius": "4px"}}/>
                    <button onClick={lambda { addRoad(); }} style={{"width": "100%", "padding": "8px", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                        Add Road
                    </button>
                </div>
            </div>
        </div>

        <div style={{"marginTop": "20px", "border": "1px solid #ddd", "borderRadius": "8px", "padding": "15px"}}>
            <h2>Find Route</h2>
            <div style={{"display": "grid", "gridTemplateColumns": "1fr 1fr 1fr auto", "gap": "10px", "alignItems": "flex-end"}}>
                <div>
                    <label style={{"display": "block", "marginBottom": "5px", "fontSize": "12px"}}>Start</label>
                    <select value={startPlaceId} onChange={lambda (e: ChangeEvent) { startPlaceId = e.target.value; routeInfo = None; }}
                        style={{"width": "100%", "padding": "8px", "boxSizing": "border-box", "border": "1px solid #ccc", "borderRadius": "4px"}}>
                        <option value="">Select a place</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                    </select>
                </div>
                <div>
                    <label style={{"display": "block", "marginBottom": "5px", "fontSize": "12px"}}>End</label>
                    <select value={endPlaceId} onChange={lambda (e: ChangeEvent) { endPlaceId = e.target.value; routeInfo = None; }}
                        style={{"width": "100%", "padding": "8px", "boxSizing": "border-box", "border": "1px solid #ccc", "borderRadius": "4px"}}>
                        <option value="">Select a place</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                    </select>
                </div>
                <button onClick={lambda { findRoute(); }} style={{"padding": "8px 16px", "backgroundColor": "#17a2b8", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>
                    Find Route
                </button>
            </div>

            {routeInfo and <div style={{"marginTop": "15px", "padding": "15px", "backgroundColor": "#e7f3ff", "borderRadius": "4px"}}>
                <h3>Route Found!</h3>
                <p><strong>Total Distance:</strong> {routeInfo["total_distance"]} units</p>
                <p><strong>Number of stops:</strong> {routeInfo["num_stops"]}</p>
                <p><strong>Route:</strong></p>
                <ol>
                    {[<li key={i}>{routeInfo["stops"][i]}</li> for i in range(0, len(routeInfo["stops"]))]}
                </ol>
            </div>}
        </div>
    </div>
}
