import from store { Workout, add_workout, list_workouts, delete_workout }

def WorkoutItem(workout: Workout, onDelete: Callable[[str], None]) -> JsxElement {
    has remaining: int = workout.duration_seconds,
        isRunning: bool = False,
        intervalId: float | None = None;

    can with [remaining] entry {
        if isRunning and intervalId is None {
            intervalId = setInterval(lambda {
                remaining = remaining - 1;
                if remaining <= 0 {
                    isRunning = False;
                    if intervalId is not None {
                        clearInterval(intervalId);
                    }
                    intervalId = None;
                }
            }, 1000);
        }
    }

    async def toggleTimer {
        if isRunning {
            isRunning = False;
            if intervalId is not None {
                clearInterval(intervalId);
                intervalId = None;
            }
        } else {
            isRunning = True;
        }
    }

    async def resetTimer {
        if intervalId is not None {
            clearInterval(intervalId);
            intervalId = None;
        }
        isRunning = False;
        remaining = workout.duration_seconds;
    }

    async def deleteWorkout {
        if intervalId is not None {
            clearInterval(intervalId);
        }
        await delete_workout(jid(workout));
        onDelete(jid(workout));
    }

    minutes: int = remaining // 60;
    seconds: int = remaining % 60;
    secStr: str = str(seconds) if seconds >= 10 else '0' + str(seconds);
    timeStr: str = f"{minutes}:{secStr}";

    bgColorActive: str = "#ffe8e8";
    bgColorInactive: str = "#f9f9f9";
    bgColor: str = bgColorActive if isRunning else bgColorInactive;

    buttonColorRunning: str = "#f44";
    buttonColorStopped: str = "#0a0";
    buttonColor: str = buttonColorRunning if isRunning else buttonColorStopped;
    buttonText: str = "Pause" if isRunning else "Start";

    <div style={{"border": "1px solid #ddd", "borderRadius": "8px", "padding": "15px", "marginBottom": "10px", "backgroundColor": bgColor}}>
        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "marginBottom": "10px"}}>
            <div>
                <h3 style={{"margin": "0 0 5px 0"}}>{workout.name}</h3>
                <p style={{"margin": "0", "color": "#666", "fontSize": "14px"}}>Total: {workout.duration_seconds}s</p>
            </div>
            <div style={{"fontSize": "32px", "fontWeight": "bold", "fontFamily": "monospace", "minWidth": "120px", "textAlign": "right"}}>
                {timeStr}
            </div>
        </div>
        <div style={{"display": "flex", "gap": "8px"}}>
            <button onClick={lambda { toggleTimer(); }}
                style={{"flex": "1", "padding": "10px", "backgroundColor": buttonColor, "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>
                {buttonText}
            </button>
            <button onClick={lambda { resetTimer(); }}
                style={{"flex": "1", "padding": "10px", "backgroundColor": "#666", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                Reset
            </button>
            <button onClick={lambda { deleteWorkout(); }}
                style={{"flex": "1", "padding": "10px", "backgroundColor": "#999", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                Delete
            </button>
        </div>
    </div>
}

def:pub WorkoutPage -> JsxPage {
    has workouts: list[Workout] = [],
        name: str = "",
        duration: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        workouts = await list_workouts();
        error = "";
    }

    async def addWorkout(e: FormEvent) {
        e.preventDefault();
        if not name.strip() or not duration.strip() {
            error = "Please fill in all fields";
            return;
        }
        if not duration.strip().isdigit() {
            error = "Duration must be a number";
            return;
        }
        dur: int = int(duration.strip());
        if dur <= 0 {
            error = "Duration must be positive";
            return;
        }
        made: Workout | None = None;
        made = await add_workout(name, dur);
        if made is None {
            error = "Failed to add workout";
            return;
        }
        name = "";
        duration = "";
        await load();
    }

    async def onWorkoutDeleted(_: str) {
        await load();
    }

    hasWorkouts: bool = len(workouts) > 0;

    <div>
        <div style={{"backgroundColor": "#f0f0f0", "padding": "20px", "borderRadius": "8px", "marginBottom": "20px"}}>
            <h2 style={{"marginTop": "0"}}>Add New Workout</h2>
            <form onSubmit={addWorkout}>
                <div style={{"marginBottom": "12px"}}>
                    <input placeholder="Workout name (e.g., Running, Cycling)" value={name}
                        onChange={lambda (e: ChangeEvent) { name = e.target.value; }}
                        style={{"width": "100%", "padding": "10px", "boxSizing": "border-box", "borderRadius": "4px", "border": "1px solid #ccc"}}/>
                </div>
                <div style={{"marginBottom": "12px"}}>
                    <input placeholder="Duration in seconds" value={duration}
                        onChange={lambda (e: ChangeEvent) { duration = e.target.value; }}
                        style={{"width": "100%", "padding": "10px", "boxSizing": "border-box", "borderRadius": "4px", "border": "1px solid #ccc"}}/>
                </div>
                {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
                <button type="submit" style={{"width": "100%", "padding": "12px", "backgroundColor": "#00a", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold", "fontSize": "16px"}}>
                    Add Workout
                </button>
            </form>
        </div>

        <div>
            {not hasWorkouts and <p style={{"textAlign": "center", "color": "#999", "marginTop": "30px"}}>No workouts yet. Add one above to get started!</p>}
            {hasWorkouts and <div>
                <h2 style={{"marginBottom": "15px"}}>Your Workouts ({len(workouts)})</h2>
                {[
                    <WorkoutItem key={jid(w)} workout={w} onDelete={onWorkoutDeleted}/>
                    for w in workouts
                ]}
            </div>}
        </div>
    </div>
}
