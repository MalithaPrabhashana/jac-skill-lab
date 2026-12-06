import from "@jac/runtime" { useNavigate }
import from store { Place, RouteResult, add_place, get_places, remove_place, add_road, get_roads, remove_road, find_shortest_path }

def:pub TripPlannerPage -> JsxPage {
    has places: list[Place] = [],
        roads: list[dict[str, str | float]] = [],
        new_place_name: str = "",
        from_place_id: str = "",
        to_place_id: str = "",
        route_distance_str: str = "",
        route_places: list[str] = [],
        error: str = "";

    can with entry { load(); }

    async def load {
        places = await get_places();
        roads = await get_roads();
    }

    async def add_place_handler(e: FormEvent) {
        e.preventDefault();
        if not new_place_name.strip() {
            error = "Place name required";
            return;
        }
        result: Place | None = None;
        result = await add_place(new_place_name);
        if result is None {
            error = "Failed to add place (duplicate?)";
            return;
        }
        error = "";
        new_place_name = "";
        await load();
    }

    async def remove_place_handler(place_id: str) {
        ok: bool = False;
        ok = await remove_place(place_id);
        if ok {
            await load();
        }
    }

    async def add_road_handler(e: FormEvent) {
        e.preventDefault();
        if not from_place_id or not to_place_id {
            error = "Select both places";
            return;
        }
        distance_str: str | None = None;
        distance_str = prompt("Enter distance:");
        if distance_str is None { return; }
        if not distance_str.strip().isdigit() and not ("." in distance_str and distance_str.replace(".", "").isdigit()) {
            error = "Invalid distance";
            return;
        }
        dist: float = float(distance_str.strip());
        if dist <= 0.0 {
            error = "Distance must be positive";
            return;
        }
        ok: bool = False;
        ok = await add_road(from_place_id, to_place_id, dist);
        if not ok {
            error = "Failed to add road";
            return;
        }
        error = "";
        from_place_id = "";
        to_place_id = "";
        await load();
    }

    async def remove_road_handler(from_id: str, to_id: str) {
        ok: bool = False;
        ok = await remove_road(from_id, to_id);
        if ok {
            await load();
        }
    }

    async def find_route(e: FormEvent) {
        e.preventDefault();
        if not from_place_id or not to_place_id {
            error = "Select start and destination";
            return;
        }
        route: RouteResult | None = None;
        route = await find_shortest_path(from_place_id, to_place_id);
        if route is None {
            error = "No route found";
            route_places = [];
            route_distance_str = "";
            return;
        }
        error = "";
        route_places = route.places;
        route_distance_str = str(route.total_distance);
    }

    <div>
        <h1>Trip Planner</h1>

        <div>
            <h2>Places</h2>
            <form onSubmit={add_place_handler}>
                <input placeholder="Place name" value={new_place_name}
                    onChange={lambda (e: ChangeEvent) { new_place_name = e.target.value; }}/>
                <button type="submit">Add Place</button>
            </form>
            <ul>
                {[
                    <li key={jid(p)}>
                        {p.name}
                        <button onClick={lambda { remove_place_handler(jid(p)); }}>Remove</button>
                    </li>
                    for p in places
                ]}
            </ul>
        </div>

        <div>
            <h2>Roads</h2>
            {len(places) > 1 and
                <form onSubmit={add_road_handler}>
                    <select value={from_place_id}
                        onChange={lambda (e: ChangeEvent) { from_place_id = e.target.value; }}>
                        <option value="">From...</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                    </select>
                    <select value={to_place_id}
                        onChange={lambda (e: ChangeEvent) { to_place_id = e.target.value; }}>
                        <option value="">To...</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                    </select>
                    <button type="submit">Add Road</button>
                </form>
            }
            <ul>
                {[
                    <li key={str(r["from_id"]) + "-" + str(r["to_id"])}>
                        {r["from"]} → {r["to"]}: {r["distance"]}
                        <button onClick={lambda { remove_road_handler(str(r["from_id"]), str(r["to_id"])); }}>Remove</button>
                    </li>
                    for r in roads
                ]}
            </ul>
        </div>

        <div>
            <h2>Find Route</h2>
            {len(places) > 1 and
                <form onSubmit={find_route}>
                    <select value={from_place_id}
                        onChange={lambda (e: ChangeEvent) { from_place_id = e.target.value; }}>
                        <option value="">Start...</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                    </select>
                    <select value={to_place_id}
                        onChange={lambda (e: ChangeEvent) { to_place_id = e.target.value; }}>
                        <option value="">Destination...</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in places]}
                    </select>
                    <button type="submit">Find Shortest Route</button>
                </form>
            }
            {len(route_places) > 0 and
                <div>
                    <h3>Route: {" → ".join(route_places)}</h3>
                    <p>Total distance: {route_distance_str}</p>
                </div>
            }
        </div>

        {error and <p>{error}</p>}
    </div>
}
