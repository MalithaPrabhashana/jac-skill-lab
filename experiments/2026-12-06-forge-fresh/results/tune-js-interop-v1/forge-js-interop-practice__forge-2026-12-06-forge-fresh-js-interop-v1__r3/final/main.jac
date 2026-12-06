import from store { Workout, add_workout, list_workouts, remove_workout }
import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn, SignupResult, ChangeEvent, FormEvent }

def WorkoutTimer(workout: Workout, onRemove: Callable) -> JsxElement {
    has remaining: int = 0,
        running: bool = False,
        finished: bool = False,
        timer_id: float | None = None;

    def start {
        if running { return; }
        if timer_id is not None { clearInterval(timer_id); }
        running = True;
        finished = False;
        remaining = workout.seconds;
        timer_id = setInterval(lambda { tick(); }, 1000);
    }

    def tick {
        remaining = remaining - 1;
        if remaining <= 0 {
            remaining = 0;
            running = False;
            finished = True;
            if timer_id is not None { clearInterval(timer_id); }
        }
    }

    status: str = "Done!" if finished else (f"{remaining}s left" if running else "Ready");
    <div>
        <p><strong>{workout.name}</strong> — {status}</p>
        <button onClick={lambda { start(); }}>{"Restart" if finished else "Start"}</button>
        <button onClick={lambda { onRemove(); }}>Remove</button>
    </div>
}

def Login(onDone: Callable) -> JsxElement {
    has username: str = "",
        password: str = "",
        error: str = "";

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        onDone();
    }

    async def signUp {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div>
        <h1>Workout Log</h1>
        <input placeholder="Username" value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
        <input placeholder="Password" type="password" value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
        <button onClick={lambda { signUp(); }}>Sign up</button>
        <button onClick={lambda { logIn(); }}>Log in</button>
        {error and <p style={{"color": "red"}}>{error}</p>}
    </div>
}

def:pub app -> JsxElement {
    has loggedIn: bool = jacIsLoggedIn(),
        workouts: list[Workout] = [],
        name: str = "",
        seconds: str = "",
        error: str = "";

    async def load {
        workouts = await list_workouts();
    }

    async def addWorkout(e: FormEvent) {
        e.preventDefault();
        if not name.strip() or not seconds.strip() {
            error = "Please fill in all fields";
            return;
        }
        if not seconds.strip().isdigit() or int(seconds.strip()) <= 0 {
            error = "Seconds must be a positive number";
            return;
        }
        made: Workout | None = None;
        made = await add_workout(name, int(seconds.strip()));
        if made is None {
            error = "Failed to add workout";
            return;
        }
        error = "";
        name = "";
        seconds = "";
        await load();
    }

    async def removeWorkout(id: str) {
        await remove_workout(id);
        await load();
    }

    async def logOut {
        jacLogout();
        loggedIn = False;
    }

    <div>
        {loggedIn and
            <div>
                <h1>Workout Log</h1>
                <button onClick={lambda { logOut(); }}>Log out</button>
                <form onSubmit={addWorkout}>
                    <input placeholder="Workout name" value={name}
                        onChange={lambda (e: ChangeEvent) { name = e.target.value; }}/>
                    <input placeholder="Seconds" type="number" value={seconds}
                        onChange={lambda (e: ChangeEvent) { seconds = e.target.value; }}/>
                    <button type="submit">Add Workout</button>
                </form>
                {error and <p style={{"color": "red"}}>{error}</p>}
                {workouts and <ul>
                    {[
                        <li key={jid(w)}>
                            <WorkoutTimer workout={w} onRemove={lambda { removeWorkout(jid(w)); }}/>
                        </li>
                        for w in workouts
                    ]}
                </ul>}
                {not workouts and <p>No workouts yet. Add one to get started!</p>}
            </div>
        }
        {not loggedIn and <Login onDone={lambda { loggedIn = True; load(); }}/>}
    </div>
}
