import from store { Place, add_place, list_places, remove_place, add_road, list_roads, find_shortest_path }

def:pub AppPage -> JsxPage {
    has places: list[Place] = [],
        roads: list[tuple[str, str, float]] = [],
        newPlaceName: str = "",
        fromPlaceId: str = "",
        toPlaceId: str = "",
        roadDistance: str = "",
        startPlaceId: str = "",
        endPlaceId: str = "",
        pathResult: list[str] = [],
        pathDistance: float = 0.0,
        pathError: str = "",
        placeError: str = "",
        roadError: str = "";

    can with entry { load(); }

    async def load {
        places = await list_places();
        roads = await list_roads();
        pathResult = [];
        pathDistance = 0.0;
        pathError = "";
    }

    async def addPlace(e: FormEvent) {
        e.preventDefault();
        placeError = "";
        if not newPlaceName.strip() {
            placeError = "Place name required";
            return;
        }
        made: Place | None = None;
        made = await add_place(newPlaceName);
        if made is None {
            placeError = "Failed to add place";
            return;
        }
        newPlaceName = "";
        await load();
    }

    async def deletePlace(id: str) {
        await remove_place(id);
        await load();
    }

    async def addRoad(e: FormEvent) {
        e.preventDefault();
        roadError = "";
        if not fromPlaceId or not toPlaceId or not roadDistance.strip() {
            roadError = "All fields required";
            return;
        }
        distance: float = 0.0;
        try {
            distance = float(roadDistance.strip());
        } except (Exception) {
            roadError = "Distance must be a number";
            return;
        }
        if distance <= 0 {
            roadError = "Distance must be positive";
            return;
        }
        ok: bool = False;
        ok = await add_road(fromPlaceId, toPlaceId, distance);
        if not ok {
            roadError = "Failed to add road";
            return;
        }
        fromPlaceId = "";
        toPlaceId = "";
        roadDistance = "";
        await load();
    }

    async def findPath(e: FormEvent) {
        e.preventDefault();
        pathError = "";
        pathResult = [];
        pathDistance = 0.0;

        if not startPlaceId or not endPlaceId {
            pathError = "Select both start and end places";
            return;
        }

        result: tuple[list[str], float] = ([], 0.0);
        result = await find_shortest_path(startPlaceId, endPlaceId);

        pathResult = result[0];
        pathDistance = result[1];

        if len(pathResult) == 0 {
            pathError = "No route found";
        }
    }

    def get_place_name(place_id: str) -> str {
        for p in places {
            if jid(p) == place_id {
                return p.name;
            }
        }
        return "?";
    }

    return <div style={{"fontFamily": "sans-serif", "maxWidth": "1200px", "margin": "0 auto", "padding": "20px"}}>
        <h1>Trip Planner</h1>

        <div style={{"display": "grid", "gridTemplateColumns": "1fr 1fr", "gap": "20px", "marginBottom": "30px"}}>
            <div style={{"border": "1px solid #ddd", "padding": "15px", "borderRadius": "8px"}}>
                <h2>Places</h2>
                <form onSubmit={addPlace} style={{"marginBottom": "15px"}}>
                    <input placeholder="New place" value={newPlaceName}
                        onChange={lambda (e: ChangeEvent) { newPlaceName = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "borderRadius": "4px", "border": "1px solid #ddd", "boxSizing": "border-box"}}/>
                    <button type="submit" style={{"width": "100%", "padding": "8px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                        Add Place
                    </button>
                </form>
                {placeError and <p style={{"color": "red", "marginBottom": "10px"}}>{placeError}</p>}
                <ul style={{"listStyle": "none", "padding": "0"}}>
                    {[
                        <li key={jid(p)} style={{"padding": "10px", "backgroundColor": "#f5f5f5", "marginBottom": "8px", "borderRadius": "4px", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                            <span>{p.name}</span>
                            <button onClick={lambda { deletePlace(jid(p)); }} style={{"padding": "4px 8px", "backgroundColor": "#cc0000", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "12px"}}>
                                Delete
                            </button>
                        </li>
                        for p in places
                    ]}
                </ul>
            </div>

            <div style={{"border": "1px solid #ddd", "padding": "15px", "borderRadius": "8px"}}>
                <h2>Roads</h2>
                <form onSubmit={addRoad} style={{"marginBottom": "15px"}}>
                    <select value={fromPlaceId}
                        onChange={lambda (e: ChangeEvent) { fromPlaceId = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "borderRadius": "4px", "border": "1px solid #ddd", "boxSizing": "border-box"}}>
                        <option value="">From place</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                    </select>
                    <select value={toPlaceId}
                        onChange={lambda (e: ChangeEvent) { toPlaceId = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "borderRadius": "4px", "border": "1px solid #ddd", "boxSizing": "border-box"}}>
                        <option value="">To place</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                    </select>
                    <input placeholder="Distance" type="number" step="0.1" value={roadDistance}
                        onChange={lambda (e: ChangeEvent) { roadDistance = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "borderRadius": "4px", "border": "1px solid #ddd", "boxSizing": "border-box"}}/>
                    <button type="submit" style={{"width": "100%", "padding": "8px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                        Add Road
                    </button>
                </form>
                {roadError and <p style={{"color": "red", "marginBottom": "10px"}}>{roadError}</p>}
                <div style={{"fontSize": "14px"}}>
                    {roads and len(roads) > 0 and <ul style={{"listStyle": "none", "padding": "0"}}>
                        {[
                            <li key={i} style={{"padding": "8px", "backgroundColor": "#f5f5f5", "marginBottom": "6px", "borderRadius": "4px"}}>
                                {get_place_name(r[0])} → {get_place_name(r[1])} ({r[2]} km)
                            </li>
                            for (i, r) in enumerate(roads)
                        ]}
                    </ul>}
                    {roads and len(roads) == 0 and <p style={{"color": "#999"}}>No roads yet</p>}
                </div>
            </div>
        </div>

        <div style={{"border": "1px solid #ddd", "padding": "15px", "borderRadius": "8px"}}>
            <h2>Find Route</h2>
            <form onSubmit={findPath} style={{"marginBottom": "15px"}}>
                <select value={startPlaceId}
                    onChange={lambda (e: ChangeEvent) { startPlaceId = e.target.value; }}
                    style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "borderRadius": "4px", "border": "1px solid #ddd", "boxSizing": "border-box"}}>
                    <option value="">Start place</option>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                </select>
                <select value={endPlaceId}
                    onChange={lambda (e: ChangeEvent) { endPlaceId = e.target.value; }}
                    style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "borderRadius": "4px", "border": "1px solid #ddd", "boxSizing": "border-box"}}>
                    <option value="">End place</option>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                </select>
                <button type="submit" style={{"width": "100%", "padding": "10px", "backgroundColor": "#00aa00", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    Find Shortest Route
                </button>
            </form>

            {pathError and <p style={{"color": "red", "marginBottom": "15px"}}>{pathError}</p>}

            {pathResult and len(pathResult) > 0 and <div style={{"backgroundColor": "#e8f5e9", "padding": "15px", "borderRadius": "8px"}}>
                <h3 style={{"marginTop": "0"}}>Shortest Route</h3>
                <div style={{"marginBottom": "15px"}}>
                    <strong>Total Distance:</strong> {pathDistance} km
                </div>
                <div>
                    <strong>Route:</strong>
                    <ol style={{"paddingLeft": "20px"}}>
                        {[
                            <li key={i}>{get_place_name(pid)}</li>
                            for (i, pid) in enumerate(pathResult)
                        ]}
                    </ol>
                </div>
            </div>}
        </div>
    </div>;
}
