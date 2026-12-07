import from store { Place, RoadInfo, PathResult, add_place, add_road, list_places, list_roads, get_shortest_path }

def:pub TripPlanner -> JsxPage {
    has places: list[Place] = [],
        roads: list[RoadInfo] = [],
        newPlace: str = "",
        fromPlace: str = "",
        toPlace: str = "",
        distance: str = "",
        startPlace: str = "",
        endPlace: str = "",
        pathResult: PathResult | None = None,
        error: str = "";

    can with entry { load(); }

    async def load {
        places = await list_places();
        roads = await list_roads();
        if len(places) == 0 {
            startPlace = "";
            endPlace = "";
        }
    }

    async def addPlace(e: FormEvent) {
        e.preventDefault();
        error = "";
        result: Place | None = None;
        result = await add_place(newPlace);
        if result is None {
            error = "Failed to add place (duplicate name?)";
            return;
        }
        newPlace = "";
        await load();
    }

    async def addRoad(e: FormEvent) {
        e.preventDefault();
        error = "";
        if not distance.strip() or not distance.strip().replace(".", "").isdigit() {
            error = "Invalid distance";
            return;
        }
        dist_val: float = float(distance);
        success: bool = False;
        success = await add_road(fromPlace, toPlace, dist_val);
        if not success {
            error = "Failed to add road";
            return;
        }
        fromPlace = "";
        toPlace = "";
        distance = "";
        await load();
    }

    async def findPath(e: FormEvent) {
        e.preventDefault();
        error = "";
        pathResult = None;
        result: PathResult | None = None;
        result = await get_shortest_path(startPlace, endPlace);
        if result is None {
            error = "No route found";
            return;
        }
        pathResult = result;
    }

    <div>
        <div style={{"display": "grid", "gridTemplateColumns": "1fr 1fr", "gap": "20px"}}>
            <div style={{"padding": "15px", "border": "1px solid #ddd", "borderRadius": "5px"}}>
                <h3>Add Place</h3>
                <form onSubmit={addPlace}>
                    <input
                        type="text"
                        placeholder="Place name"
                        value={newPlace}
                        onChange={lambda (e: ChangeEvent) { newPlace = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}
                    />
                    <button type="submit">Add Place</button>
                </form>
            </div>

            <div style={{"padding": "15px", "border": "1px solid #ddd", "borderRadius": "5px"}}>
                <h3>Add Road</h3>
                <form onSubmit={addRoad}>
                    <select
                        value={fromPlace}
                        onChange={lambda (e: ChangeEvent) { fromPlace = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}
                    >
                        <option value="">From...</option>
                        {[<option key={jid(p)} value={p.name}>{p.name}</option> for p in places]}
                    </select>
                    <select
                        value={toPlace}
                        onChange={lambda (e: ChangeEvent) { toPlace = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}
                    >
                        <option value="">To...</option>
                        {[<option key={jid(p)} value={p.name}>{p.name}</option> for p in places]}
                    </select>
                    <input
                        type="number"
                        placeholder="Distance"
                        value={distance}
                        onChange={lambda (e: ChangeEvent) { distance = e.target.value; }}
                        style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}
                        min="0.1"
                        step="0.1"
                    />
                    <button type="submit">Add Road</button>
                </form>
            </div>
        </div>

        <div style={{"marginTop": "20px", "padding": "15px", "border": "1px solid #ddd", "borderRadius": "5px"}}>
            <h3>Find Shortest Route</h3>
            <form onSubmit={findPath}>
                <select
                    value={startPlace}
                    onChange={lambda (e: ChangeEvent) { startPlace = e.target.value; }}
                    style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}
                >
                    <option value="">From...</option>
                    {[<option key={jid(p)} value={p.name}>{p.name}</option> for p in places]}
                </select>
                <select
                    value={endPlace}
                    onChange={lambda (e: ChangeEvent) { endPlace = e.target.value; }}
                    style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}
                >
                    <option value="">To...</option>
                    {[<option key={jid(p)} value={p.name}>{p.name}</option> for p in places]}
                </select>
                <button type="submit">Find Route</button>
            </form>
            {error and <p style={{"color": "red"}}>{error}</p>}
            {pathResult and <div style={{"marginTop": "15px", "padding": "10px", "backgroundColor": "#f0f0f0", "borderRadius": "5px"}}>
                <p><strong>Route:</strong> {" → ".join(pathResult.path)}</p>
                <p><strong>Total Distance:</strong> {str(pathResult.distance)} km</p>
            </div>}
        </div>

        <div style={{"marginTop": "20px", "display": "grid", "gridTemplateColumns": "1fr 1fr", "gap": "20px"}}>
            <div>
                <h3>Places</h3>
                <ul>
                    {[<li key={jid(p)}>{p.name}</li> for p in places]}
                </ul>
            </div>
            <div>
                <h3>Roads</h3>
                <ul>
                    {[<li key={jid(r.from_place) + jid(r.to_place)}>{r.from_place.name} → {r.to_place.name}: {str(r.distance)} km</li> for r in roads]}
                </ul>
            </div>
        </div>
    </div>
}
