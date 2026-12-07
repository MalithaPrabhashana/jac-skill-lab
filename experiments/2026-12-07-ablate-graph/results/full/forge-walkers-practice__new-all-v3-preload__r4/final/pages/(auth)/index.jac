import from "@jac/runtime" { Link }
import from store {
    Place, add_place, list_places, add_road, list_roads,
    remove_place, remove_road, find_route
}

def:pub TripPlanner -> JsxPage {
    has places: list[Place] = [],
        roads: list[tuple[str, str, float]] = [],
        newPlaceName: str = "",
        newPlaceDesc: str = "",
        fromPlaceId: str = "",
        toPlaceId: str = "",
        roadDistance: str = "",
        startPlaceId: str = "",
        endPlaceId: str = "",
        routePath: list[str] = [],
        routeDistance: float = 0.0,
        routeError: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        places = await list_places();
        roads = await list_roads();
        routePath = [];
        routeDistance = 0.0;
        routeError = "";
        newPlaceName = "";
        newPlaceDesc = "";
        fromPlaceId = "";
        toPlaceId = "";
        roadDistance = "";
    }

    async def addPlace {
        made: Place | None = None;
        made = await add_place(newPlaceName, newPlaceDesc);
        if made is None {
            error = "Place not added (empty or duplicate?)";
            return;
        }
        error = "";
        await load();
    }

    async def addRoad {
        if not roadDistance.strip().isdigit() {
            error = "Invalid distance";
            return;
        }
        dist: float = float(roadDistance);
        if dist <= 0.0 {
            error = "Distance must be positive";
            return;
        }
        ok: bool = False;
        ok = await add_road(fromPlaceId, toPlaceId, dist);
        if not ok {
            error = "Road not added";
            return;
        }
        error = "";
        await load();
    }

    async def deletePlace(placeId: str) {
        await remove_place(placeId);
        await load();
    }

    async def findRoute {
        if startPlaceId == "" or endPlaceId == "" {
            routeError = "Select start and destination";
            return;
        }
        result: tuple[list[str], float] | None = None;
        result = await find_route(startPlaceId, endPlaceId);
        if result is None {
            routeError = "No route found";
            routePath = [];
            routeDistance = 0.0;
            return;
        }
        routePath = result[0];
        routeDistance = result[1];
        routeError = "";
    }

    <div style={{"maxWidth": "1200px", "margin": "0 auto"}}>
        <h1>Trip Planner</h1>

        <div style={{"display": "grid", "gridTemplateColumns": "1fr 1fr", "gap": "30px"}}>
            <div>
                <h2>Places</h2>
                <div style={{"marginBottom": "20px", "padding": "15px", "border": "1px solid #ddd", "borderRadius": "5px"}}>
                    <input placeholder="Place name" value={newPlaceName}
                        onChange={lambda (e: ChangeEvent) { newPlaceName = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}/>
                    <input placeholder="Description" value={newPlaceDesc}
                        onChange={lambda (e: ChangeEvent) { newPlaceDesc = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}/>
                    <button onClick={lambda { addPlace(); }} style={{"padding": "8px 15px", "cursor": "pointer"}}>
                        Add Place
                    </button>
                </div>
                {error and <p style={{"color": "red"}}>{error}</p>}
                <ul style={{"listStyle": "none", "padding": "0"}}>
                    {[
                        <li key={jid(p)} style={{"marginBottom": "10px", "padding": "10px", "border": "1px solid #eee", "borderRadius": "3px"}}>
                            <strong>{p.name}</strong>
                            {p.description and <div style={{"fontSize": "0.9em", "color": "#666"}}>{p.description}</div>}
                            <button onClick={lambda { deletePlace(jid(p)); }} style={{"marginTop": "5px", "padding": "4px 10px", "cursor": "pointer", "fontSize": "0.9em"}}>
                                Delete
                            </button>
                        </li>
                        for p in places
                    ]}
                </ul>
            </div>

            <div>
                <h2>Roads</h2>
                <div style={{"marginBottom": "20px", "padding": "15px", "border": "1px solid #ddd", "borderRadius": "5px"}}>
                    <select value={fromPlaceId}
                        onChange={lambda (e: ChangeEvent) { fromPlaceId = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}>
                        <option value="">From place</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                    </select>
                    <select value={toPlaceId}
                        onChange={lambda (e: ChangeEvent) { toPlaceId = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}>
                        <option value="">To place</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                    </select>
                    <input placeholder="Distance (km)" value={roadDistance} type="number" step="0.1"
                        onChange={lambda (e: ChangeEvent) { roadDistance = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}/>
                    <button onClick={lambda { addRoad(); }} style={{"padding": "8px 15px", "cursor": "pointer"}}>
                        Add Road
                    </button>
                </div>
                <ul style={{"listStyle": "none", "padding": "0"}}>
                    {[
                        <li key={f"{r[0]}{r[1]}"} style={{"marginBottom": "10px", "padding": "10px", "border": "1px solid #eee", "borderRadius": "3px"}}>
                            <strong>{r[0]}</strong> → <strong>{r[1]}</strong>: {r[2]} km
                        </li>
                        for r in roads
                    ]}
                </ul>
            </div>
        </div>

        <div style={{"marginTop": "30px", "padding": "20px", "border": "2px solid #007bff", "borderRadius": "5px", "backgroundColor": "#f8f9fa"}}>
            <h2>Find Route</h2>
            <div style={{"display": "grid", "gridTemplateColumns": "1fr 1fr 1fr auto", "gap": "10px", "marginBottom": "15px"}}>
                <select value={startPlaceId}
                    onChange={lambda (e: ChangeEvent) { startPlaceId = e.target.value; }}
                    style={{"padding": "8px", "boxSizing": "border-box"}}>
                    <option value="">Start</option>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                </select>
                <select value={endPlaceId}
                    onChange={lambda (e: ChangeEvent) { endPlaceId = e.target.value; }}
                    style={{"padding": "8px", "boxSizing": "border-box"}}>
                    <option value="">Destination</option>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                </select>
                <div></div>
                <button onClick={lambda { findRoute(); }} style={{"padding": "8px 15px", "cursor": "pointer", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "3px"}}>
                    Find Route
                </button>
            </div>

            {routeError and <p style={{"color": "red"}}>{routeError}</p>}

            {routePath and len(routePath) > 0 and <div>
                <div style={{"marginBottom": "15px", "padding": "15px", "backgroundColor": "white", "borderRadius": "3px"}}>
                    <h3>Route ({len(routePath)} stops)</h3>
                    <div style={{"fontSize": "1.1em", "marginBottom": "10px"}}>
                        {routePath and <div>
                            {routePath[0]}
                            {len(routePath) > 1 and [
                                <span key={i} style={{"marginLeft": "10px"}}>
                                    <span style={{"color": "#999"}}>→</span> {routePath[i]}
                                </span>
                                for i in range(1, len(routePath))
                            ]}
                        </div>}
                    </div>
                    <p style={{"fontSize": "1.2em", "fontWeight": "bold", "color": "#007bff"}}>
                        Total Distance: {routeDistance} km
                    </p>
                </div>
            </div>}
        </div>
    </div>
}
