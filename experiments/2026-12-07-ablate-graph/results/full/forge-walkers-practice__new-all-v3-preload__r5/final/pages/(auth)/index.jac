import from store {
    Place, add_place, list_places, add_road, list_roads, remove_place,
    remove_road, find_shortest_path, PathResult
}

def:pub HomePage -> JsxPage {
    has places: list[Place] = [],
        roads: list[tuple[str, str, float]] = [],
        newPlaceName: str = "",
        newRoadFrom: str = "",
        newRoadTo: str = "",
        newRoadDist: str = "",
        searchFrom: str = "",
        searchTo: str = "",
        pathResult: PathResult | None = None,
        pathResultStr: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        places = await list_places();
        roads = await list_roads();
    }

    async def addPlace(e: FormEvent) {
        e.preventDefault();
        if newPlaceName.strip() == "" {
            error = "Place name required";
            return;
        }
        result: Place | None = None;
        result = await add_place(newPlaceName);
        if result is None {
            error = "Could not add place";
            return;
        }
        error = "";
        newPlaceName = "";
        await load();
    }

    async def addRoad(e: FormEvent) {
        e.preventDefault();
        if newRoadFrom == "" or newRoadTo == "" or newRoadDist.strip() == "" {
            error = "All fields required";
            return;
        }
        distance: float = 0.0;
        if not newRoadDist.strip().isdigit() and "." not in newRoadDist {
            error = "Distance must be a number";
            return;
        }
        distance = float(newRoadDist);
        ok: bool = False;
        ok = await add_road(newRoadFrom, newRoadTo, distance);
        if not ok {
            error = "Could not add road";
            return;
        }
        error = "";
        newRoadFrom = "";
        newRoadTo = "";
        newRoadDist = "";
        await load();
    }

    async def findPath(e: FormEvent) {
        e.preventDefault();
        if searchFrom == "" or searchTo == "" {
            error = "Select start and destination";
            return;
        }
        pathResult = await find_shortest_path(searchFrom, searchTo);
        if pathResult and pathResult.found {
            pathResultStr = pathResult.stops[0];
            for i in range(1, len(pathResult.stops)) {
                pathResultStr = pathResultStr + " → " + pathResult.stops[i];
            }
            error = "";
        } else {
            error = "No route found";
        }
    }

    async def doDeletePlace(name: str) {
        await remove_place(name);
        await load();
    }

    async def doDeleteRoad(from_name: str, to_name: str) {
        await remove_road(from_name, to_name);
        await load();
    }

    <div>
        <style>
            {".planner-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 30px; margin-top: 30px; }" +
             ".form-container { margin-bottom: 20px; }" +
             ".form-input { width: 100%; padding: 8px; margin-bottom: 10px; box-sizing: border-box; }" +
             ".form-button { width: 100%; padding: 8px; cursor: pointer; }" +
             ".item-list { list-style: none; padding: 0; margin: 0; }" +
             ".item-row { padding: 10px; border-bottom: 1px solid #eee; display: flex; justify-content: space-between; align-items: center; }" +
             ".delete-btn { padding: 4px 8px; cursor: pointer; background: #ffcccc; border: none; }" +
             ".search-container { margin-top: 30px; padding: 20px; border: 1px solid #ccc; border-radius: 8px; }" +
             ".search-form { display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 10px; }" +
             ".result-found { margin-top: 20px; padding: 15px; background: #e8f5e9; border-radius: 4px; }" +
             ".result-not-found { margin-top: 20px; padding: 15px; background: #ffebee; border-radius: 4px; }" +
             ".error-msg { margin-top: 10px; color: red; }"}
        </style>

        <div className="planner-grid">
            <div className="places-section">
                <h2>Places</h2>
                <form onSubmit={addPlace} className="form-container">
                    <input placeholder="New place" value={newPlaceName}
                        onChange={lambda (e: ChangeEvent) { newPlaceName = e.target.value; }}
                        className="form-input"/>
                    <button type="submit" className="form-button">
                        Add Place
                    </button>
                </form>
                <ul className="item-list">
                    {[
                        <li key={p.name} className="item-row">
                            <span>{p.name}</span>
                            <button type="button" onClick={lambda {
                                async def del_it { await doDeletePlace(p.name); }
                                del_it();
                            }} className="delete-btn">
                                Delete
                            </button>
                        </li>
                        for p in places
                    ]}
                </ul>
            </div>

            <div className="roads-section">
                <h2>Roads</h2>
                <form onSubmit={addRoad} className="form-container">
                    <select value={newRoadFrom}
                        onChange={lambda (e: ChangeEvent) { newRoadFrom = e.target.value; }}
                        className="form-input">
                        <option value="">From...</option>
                        {[<option key={p.name} value={p.name}>{p.name}</option> for p in places]}
                    </select>
                    <select value={newRoadTo}
                        onChange={lambda (e: ChangeEvent) { newRoadTo = e.target.value; }}
                        className="form-input">
                        <option value="">To...</option>
                        {[<option key={p.name} value={p.name}>{p.name}</option> for p in places]}
                    </select>
                    <input placeholder="Distance" value={newRoadDist}
                        onChange={lambda (e: ChangeEvent) { newRoadDist = e.target.value; }}
                        className="form-input"/>
                    <button type="submit" className="form-button">
                        Add Road
                    </button>
                </form>
                <ul className="item-list">
                    {[
                        <li key={r[0] + "-" + r[1]} className="item-row">
                            <span>{r[0]} → {r[1]} ({r[2]} km)</span>
                            <button type="button" onClick={lambda {
                                async def del_road { await doDeleteRoad(r[0], r[1]); }
                                del_road();
                            }} className="delete-btn">
                                Delete
                            </button>
                        </li>
                        for r in roads
                    ]}
                </ul>
            </div>
        </div>

        <div className="search-container">
            <h2>Find Shortest Route</h2>
            <form onSubmit={findPath} className="search-form">
                <select value={searchFrom}
                    onChange={lambda (e: ChangeEvent) { searchFrom = e.target.value; }}>
                    <option value="">From...</option>
                    {[<option key={p.name} value={p.name}>{p.name}</option> for p in places]}
                </select>
                <select value={searchTo}
                    onChange={lambda (e: ChangeEvent) { searchTo = e.target.value; }}>
                    <option value="">To...</option>
                    {[<option key={p.name} value={p.name}>{p.name}</option> for p in places]}
                </select>
                <button type="submit">Find Route</button>
            </form>

            {pathResult and pathResult.found and <div className="result-found">
                <h3>Route Found!</h3>
                <p><strong>Stops:</strong> {pathResultStr}</p>
                <p><strong>Total Distance:</strong> {pathResult.total_distance} km</p>
            </div>}
            {pathResult and not pathResult.found and <div className="result-not-found">
                <p>No route found between selected places</p>
            </div>}
            {error and <p className="error-msg">{error}</p>}
        </div>
    </div>
}
