import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn }
import from store { Workout, add_workout, list_workouts, remove_workout }

def:pub app -> JsxElement {
    has loggedIn: bool = jacIsLoggedIn(),
        workouts: list[Workout] = [],
        name: str = "",
        seconds: str = "",
        error: str = "",
        username: str = "",
        password: str = "",
        timers: dict[str, int] = {},
        running: dict[str, int] = {},
        update_trigger: int = 0;

    async def load_workouts {
        workouts = await list_workouts();
    }

    async def handle_login {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if ok {
            loggedIn = True;
            username = "";
            password = "";
            error = "";
            await load_workouts();
        } else {
            error = "Login failed";
        }
    }

    async def handle_signup {
        res: any = None;
        res = await jacSignup(username, password);
        if res is not None and res.success {
            await handle_login();
        } else {
            error = "Sign up failed";
        }
    }

    async def handle_add_workout(e: FormEvent) {
        e.preventDefault();
        if not name.strip() or not seconds.strip().isdigit() {
            error = "Invalid input";
            return;
        }
        sec: int = int(seconds.strip());
        if sec <= 0 {
            error = "Duration must be positive";
            return;
        }
        made: Workout | None = None;
        made = await add_workout(name.strip(), sec);
        if made is None {
            error = "Failed to add workout";
            return;
        }
        error = "";
        name = "";
        seconds = "";
        await load_workouts();
    }

    async def handle_delete(id: str) {
        await remove_workout(id);
        if id in timers {
            del timers[id];
        }
        if id in running {
            del running[id];
        }
        await load_workouts();
    }

    def start_timer(workout_id: str, total_secs: int) {
        if workout_id not in timers {
            timers[workout_id] = total_secs;
            running[workout_id] = 1;
        } else {
            if not running[workout_id] {
                running[workout_id] = 1;
            }
        }

        def tick() {
            if workout_id in timers and running[workout_id] {
                timers[workout_id] = timers[workout_id] - 1;
                update_trigger = update_trigger + 1;

                if timers[workout_id] <= 0 {
                    running[workout_id] = 0;
                }
            }
        }

        setInterval(tick, 1000);
    }

    def stop_timer(workout_id: str) {
        if workout_id in running {
            running[workout_id] = 0;
        }
    }

    def get_time(secs: int) -> str {
        mins: int = secs // 60;
        sec: int = secs % 60;
        s: str = f"{sec}";
        if sec < 10 { s = f"0{sec}"; }
        return f"{mins}:{s}";
    }

    if not loggedIn {
        return <div style={dict(maxWidth="400px", margin="50px auto", padding="20px")}>
            <h2>Workout Log</h2>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={dict(display="block", width="100%", padding="8px", marginBottom="10px", boxSizing="border-box")}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={dict(display="block", width="100%", padding="8px", marginBottom="10px", boxSizing="border-box")}/>
            <button onClick={lambda { handle_signup(); }} style={dict(width="48%", marginRight="4%")}>Sign up</button>
            <button onClick={lambda { handle_login(); }} style={dict(width="48%")}>Log in</button>
            {error and <p style={dict(color="red", marginTop="10px")}>{error}</p>}
        </div>;
    }

    return <div style={dict(padding="20px", maxWidth="600px", margin="0 auto")}>
        <div style={dict(paddingBottom="20px", borderBottom="1px solid #ccc", marginBottom="20px")}>
            <h1>Workout Log</h1>
            <button onClick={lambda { jacLogout(); loggedIn = False; }} style={dict(padding="8px 16px")}>Log out</button>
        </div>

        <h2>Add Workout</h2>
        <form onSubmit={handle_add_workout} style={dict(marginBottom="30px")}>
            <input placeholder="Workout name" value={name}
                onChange={lambda (e: ChangeEvent) { name = e.target.value; }}
                style={dict(display="block", width="100%", padding="8px", marginBottom="10px", boxSizing="border-box")}/>
            <input placeholder="Duration (seconds)" value={seconds}
                onChange={lambda (e: ChangeEvent) { seconds = e.target.value; }}
                style={dict(display="block", width="100%", padding="8px", marginBottom="10px", boxSizing="border-box")}/>
            <button type="submit" style={dict(width="100%", padding="10px")}>Add Workout</button>
        </form>
        {error and <p style={dict(color="red")}>{error}</p>}

        <h2>Workouts</h2>
        {len(workouts) == 0 and <p>No workouts yet</p>}
        <div>
            {[
                <div key={jid(w)} style={dict(border="1px solid #ddd", padding="15px", marginBottom="10px", borderRadius="5px")}>
                    <h3>{w.name}</h3>
                    <p>Duration: {w.seconds}s</p>
                    {jid(w) in timers and timers[jid(w)] > 0 and
                        <div style={dict(fontSize="24px", fontWeight="bold", color="blue", marginBottom="10px")}>
                            {get_time(timers[jid(w)])}
                        </div>
                    }
                    <div style={dict(display="flex", gap="10px")}>
                        {(jid(w) not in running or not running[jid(w)]) and
                            <button onClick={lambda { start_timer(jid(w), w.seconds); }} style={dict(flex="1")}>
                                Start
                            </button>
                        }
                        {jid(w) in running and running[jid(w)] and
                            <button onClick={lambda { stop_timer(jid(w)); }} style={dict(flex="1")}>Stop</button>
                        }
                        <button onClick={lambda { handle_delete(jid(w)); }} style={dict(flex="1", backgroundColor="#ff6b6b", color="white")}>Delete</button>
                    </div>
                </div>
                for w in workouts
            ]}
        </div>
    </div>;
}
