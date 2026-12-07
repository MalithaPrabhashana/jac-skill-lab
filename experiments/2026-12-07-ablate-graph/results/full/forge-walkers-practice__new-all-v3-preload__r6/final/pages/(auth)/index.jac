import from "@jac/runtime" { useLocation }
import from store {
    Place, add_place, list_places, remove_place,
    add_road, list_roads, remove_road, get_route, RouteResult
}

def:pub TripPlanner -> JsxPage {
    has places: list[Place] = [],
        roads: list[tuple[str, str, float]] = [],
        newPlaceName: str = "",
        newRoadFrom: str = "",
        newRoadTo: str = "",
        newRoadDistance: str = "",
        startPlace: str = "",
        endPlace: str = "",
        route: RouteResult | None = None,
        error: str = "",
        success: str = "";

    loc = useLocation();

    can with [loc.pathname] entry { load(); }

    async def load {
        places = await list_places();
        roads = await list_roads();
        route = None;
    }

    async def addPlace {
        if not newPlaceName.strip() {
            error = "Place name required";
        } else {
            result: Place | None = None;
            result = await add_place(newPlaceName);
            if result is None {
                error = "Place already exists or is invalid";
            } else {
                error = "";
                success = "Place added!";
                newPlaceName = "";
                await load();
            }
        }
    }

    async def addRoad {
        if not newRoadFrom or not newRoadTo or not newRoadDistance.strip() {
            error = "All road fields required";
        } else {
            if newRoadFrom == newRoadTo {
                error = "Cannot connect a place to itself";
            } else {
                distance: float = 0;
                distance = float(newRoadDistance);
                ok: bool = False;
                ok = await add_road(newRoadFrom, newRoadTo, distance);
                if not ok {
                    error = "Failed to add road";
                } else {
                    error = "";
                    success = "Road added!";
                    newRoadFrom = "";
                    newRoadTo = "";
                    newRoadDistance = "";
                    await load();
                }
            }
        }
    }

    async def deletePlace(id: str) {
        ok: bool = False;
        ok = await remove_place(id);
        if ok {
            success = "Place deleted!";
            await load();
        } else {
            error = "Failed to delete place";
        }
    }

    async def deleteRoad(from_id: str, to_id: str) {
        ok: bool = False;
        ok = await remove_road(from_id, to_id);
        if ok {
            success = "Road deleted!";
            await load();
        } else {
            error = "Failed to delete road";
        }
    }

    async def findRoute {
        if not startPlace or not endPlace {
            error = "Select both start and destination";
        } else {
            result: RouteResult | None = None;
            result = await get_route(startPlace, endPlace);
            if result is None {
                error = "No route found between these places";
                route = None;
            } else {
                error = "";
                route = result;
                success = "";
            }
        }
    }

    <div>
        <h2>Places</h2>
        <input placeholder="New place name" value={newPlaceName}
            onChange={lambda (e: ChangeEvent) { newPlaceName = e.target.value; }}/>
        <button onClick={lambda { addPlace(); }}>Add Place</button>

        <ul>
            {[
                <li key={jid(p)}>
                    <span>{p.name}</span>
                    <button onClick={lambda { deletePlace(jid(p)); }}>Delete</button>
                </li>
                for p in places
            ]}
        </ul>

        <h2>Roads</h2>
        <select value={newRoadFrom} onChange={lambda (e: ChangeEvent) { newRoadFrom = e.target.value; }}>
            <option value="">From...</option>
            {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
        </select>

        <select value={newRoadTo} onChange={lambda (e: ChangeEvent) { newRoadTo = e.target.value; }}>
            <option value="">To...</option>
            {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
        </select>

        <input placeholder="Distance" type="number" value={newRoadDistance}
            onChange={lambda (e: ChangeEvent) { newRoadDistance = e.target.value; }}
            step="0.1" min="0"/>
        <button onClick={lambda { addRoad(); }}>Add Road</button>

        <ul>
            {[
                <li key={r[0] + "-" + r[1]}>
                    <span>{r[0]} to {r[1]} ({r[2]} km)</span>
                    <button onClick={lambda {
                        road_from: str = r[0];
                        road_to: str = r[1];
                        for p1 in places {
                            if p1.name == road_from {
                                for p2 in places {
                                    if p2.name == road_to {
                                        deleteRoad(jid(p1), jid(p2));
                                    }
                                }
                            }
                        }
                    }}>Delete</button>
                </li>
                for r in roads
            ]}
        </ul>

        <h2>Find Route</h2>
        <select value={startPlace} onChange={lambda (e: ChangeEvent) { startPlace = e.target.value; }}>
            <option value="">Start...</option>
            {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
        </select>

        <select value={endPlace} onChange={lambda (e: ChangeEvent) { endPlace = e.target.value; }}>
            <option value="">Destination...</option>
            {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
        </select>

        <button onClick={lambda { findRoute(); }}>Find Shortest Route</button>

        {route and <div>
            <h3>Shortest Route Found!</h3>
            <p>Total Distance: {route.total_distance} km</p>
            <div>
                {[
                    <div key={place}><span>{place}</span></div>
                    for place in route.places
                ]}
            </div>
        </div>}

        {error and <p>{error}</p>}
        {success and <p>{success}</p>}
    </div>
}
