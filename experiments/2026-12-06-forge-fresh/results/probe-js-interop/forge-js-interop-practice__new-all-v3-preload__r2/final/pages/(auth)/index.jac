import from store { Workout, add_workout, list_workouts, delete_workout }

def:pub WorkoutTimer(workout_id: str, name: str, duration: int, on_delete: Callable[[str], None]) -> JsxElement {
    has remaining: int = duration,
        isRunning: bool = False;

    async def toggle {
        if isRunning {
            isRunning = False;
        } else {
            isRunning = True;
            id: float = setInterval(lambda {
                if isRunning {
                    remaining = remaining - 1;
                    if remaining <= 0 {
                        isRunning = False;
                        remaining = duration;
                        clearInterval(id);
                    }
                }
            }, 1000);
        }
    }

    async def reset {
        isRunning = False;
        remaining = duration;
    }

    txt: str = "Stop" if isRunning else "Start";

    <div style={{"border": "1px solid #333", "padding": "12px", "margin": "10px 0", "borderRadius": "4px"}}>
        <h4 style={{"margin": "0 0 8px 0"}}>{name}</h4>
        <div style={{"fontSize": "28px", "fontWeight": "bold", "color": "#0066cc", "marginBottom": "8px"}}>
            {remaining}s
        </div>
        <button onClick={lambda { toggle(); }} style={{"marginRight": "4px", "padding": "6px 12px"}}>
            {txt}
        </button>
        <button onClick={lambda { reset(); }} style={{"marginRight": "4px", "padding": "6px 12px"}}>
            Reset
        </button>
        <button onClick={lambda { on_delete(workout_id); }} style={{"padding": "6px 12px", "background": "#d00", "color": "white", "border": "none", "borderRadius": "2px"}}>
            Delete
        </button>
    </div>
}

def:pub Home -> JsxPage {
    has workouts: list[Workout] = [],
        wn: str = "",
        wd: str = "";

    can with entry { load(); }

    async def load {
        workouts = await list_workouts();
    }

    async def addw {
        if not wn.strip() or not wd.strip() { return; }
        if not wd.strip().isdigit() { return; }
        d: int = int(wd.strip());
        if d <= 0 { return; }
        await add_workout(wn.strip(), d);
        wn = "";
        wd = "";
        await load();
    }

    async def delw(id: str) {
        await delete_workout(id);
        await load();
    }

    <div style={{"maxWidth": "600px"}}>
        <h1>Workout Log</h1>
        <div style={{"backgroundColor": "#f5f5f5", "padding": "15px", "borderRadius": "5px", "marginBottom": "20px"}}>
            <h2 style={{"marginTop": "0"}}>Add Workout</h2>
            <input placeholder="Name" value={wn}
                onChange={lambda (e: ChangeEvent) { wn = e.target.value; }}
                style={{"padding": "8px", "marginRight": "5px"}}/>
            <input placeholder="Seconds" value={wd}
                onChange={lambda (e: ChangeEvent) { wd = e.target.value; }}
                style={{"padding": "8px", "marginRight": "5px"}}/>
            <button onClick={lambda { addw(); }} style={{"padding": "8px"}}>Add</button>
        </div>
        <h2>Your Workouts</h2>
        {len(workouts) > 0 and (
            <div>
                {[
                    <WorkoutTimer
                        key={jid(w)}
                        workout_id={jid(w)}
                        name={w.name}
                        duration={w.duration}
                        on_delete={lambda (i: str) { delw(i); }}
                    />
                    for w in workouts
                ]}
            </div>
        ) or (
            <p>No workouts yet!</p>
        )}
    </div>
}
