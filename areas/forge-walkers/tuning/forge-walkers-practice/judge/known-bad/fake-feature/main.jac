import from store {
    Place, Road, PlaceSummary, RoadSummary, RouteResult,
    add_place, list_places, add_road, remove_road, list_roads, find_route
}
import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn, SignupResult }

def:pub app -> JsxElement {
    has loggedIn: bool = jacIsLoggedIn(),
        username: str = "",
        password: str = "",
        authError: str = "",
        places: list[PlaceSummary] = [],
        roads: list[RoadSummary] = [],
        placeName: str = "",
        fromId: str = "",
        toId: str = "",
        distanceText: str = "",
        roadError: str = "",
        startId: str = "",
        endId: str = "",
        route: RouteResult | None = None,
        askedRoute: bool = False;

    can with [loggedIn] entry {
        if loggedIn {
            load();
        }
    }

    async def load {
        places = await list_places();
        roads = await list_roads();
    }

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            authError = "Login failed";
            return;
        }
        authError = "";
        username = "";
        password = "";
        loggedIn = True;
    }

    async def signUp {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            authError = "Sign up failed";
            return;
        }
        await logIn();
    }

    def logOut {
        jacLogout();
        loggedIn = False;
        places = [];
        roads = [];
        route = None;
        askedRoute = False;
    }

    async def addPlace(e: FormEvent) {
        e.preventDefault();
        made: PlaceSummary | None = None;
        made = await add_place(placeName);
        if made is None {
            roadError = "Could not add place";
            return;
        }
        roadError = "";
        placeName = "";
        await load();
    }

    async def addRoad(e: FormEvent) {
        e.preventDefault();
        ok: bool = False;
        if fromId == "" or toId == "" or not distanceText.strip().isdigit() {
            roadError = "Pick two places and a whole-number distance";
            return;
        }
        ok = await add_road(fromId, toId, int(distanceText.strip()));
        if not ok {
            roadError = "Could not add that road";
            return;
        }
        roadError = "";
        distanceText = "";
        route = None;
        askedRoute = False;
        await load();
    }

    async def removeRoad(from_id: str, to_id: str) {
        await remove_road(from_id, to_id);
        route = None;
        askedRoute = False;
        await load();
    }

    async def findRoute(e: FormEvent) {
        e.preventDefault();
        route = await find_route(startId, endId);
        askedRoute = True;
    }

    <>
        {not loggedIn and <div>
            <h1>Trip planner</h1>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
            <button onClick={lambda { logIn(); }}>Log in</button>
            <button onClick={lambda { signUp(); }}>Sign up</button>
            {authError and <p>{authError}</p>}
        </div>}
        {loggedIn and <div>
            <h1>Trip planner</h1>
            <button onClick={lambda { logOut(); }}>Log out</button>

            <h2>Places</h2>
            <form onSubmit={addPlace}>
                <input placeholder="Place name" value={placeName}
                    onChange={lambda (e: ChangeEvent) { placeName = e.target.value; }}/>
                <button type="submit">Add place</button>
            </form>
            <ul>
                {[<li key={p.id}>{p.name}</li> for p in places]}
            </ul>

            <h2>Roads</h2>
            <form onSubmit={addRoad}>
                <select value={fromId} onChange={lambda (e: ChangeEvent) { fromId = e.target.value; }}>
                    <option value="">From</option>
                    {[<option key={p.id} value={p.id}>{p.name}</option> for p in places]}
                </select>
                <select value={toId} onChange={lambda (e: ChangeEvent) { toId = e.target.value; }}>
                    <option value="">To</option>
                    {[<option key={p.id} value={p.id}>{p.name}</option> for p in places]}
                </select>
                <input placeholder="Distance" value={distanceText}
                    onChange={lambda (e: ChangeEvent) { distanceText = e.target.value; }}/>
                <button type="submit">Add road</button>
            </form>
            {roadError and <p>{roadError}</p>}
            <ul>
                {[
                    <li key={r.from_id + r.to_id}>
                        {f"{r.from_name} - {r.to_name} ({r.distance})"}
                        <button onClick={lambda { removeRoad(r.from_id, r.to_id); }}>Remove</button>
                    </li>
                    for r in roads
                ]}
            </ul>

            <h2>Find the shortest route</h2>
            <form onSubmit={findRoute}>
                <select value={startId} onChange={lambda (e: ChangeEvent) { startId = e.target.value; }}>
                    <option value="">Start</option>
                    {[<option key={p.id} value={p.id}>{p.name}</option> for p in places]}
                </select>
                <select value={endId} onChange={lambda (e: ChangeEvent) { endId = e.target.value; }}>
                    <option value="">Destination</option>
                    {[<option key={p.id} value={p.id}>{p.name}</option> for p in places]}
                </select>
                <button type="submit">Find route</button>
            </form>
            {askedRoute and route and route.found and <div>
                <p>{"Route: " + " -> ".join(route.stops)}</p>
                <p>{f"Total distance: {route.distance}"}</p>
            </div>}
            {askedRoute and route and not route.found and <p>No route connects those places.</p>}
        </div>}
    </>
}
