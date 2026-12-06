import from store { WorkoutSummary, add_workout, list_workouts }

def:pub WorkoutRow(workout: WorkoutSummary) -> JsxElement {
    has running: bool = False,
        finished: bool = False,
        timerRef: Ref[any] = Ref(None);

    def start {
        if running {
            return;
        }
        running = True;
        finished = False;
        timerRef.current = setTimeout(lambda { finish(); }, workout.seconds * 1000);
    }

    def finish {
        running = False;
        finished = True;
        timerRef.current = None;
    }

    status: str = "Done!" if finished else ("Running..." if running else "Not started");

    <li>
        <span>{workout.name} - {workout.seconds}s</span>
        <button onClick={lambda { start(); }}>Start</button>
        <span>{status}</span>
    </li>
}

def:pub WorkoutsPage -> JsxPage {
    has workouts: list[WorkoutSummary] = [],
        name: str = "",
        seconds_text: str = "",
        error: str = "";

    can with entry {
        load();
    }

    async def load {
        workouts = await list_workouts();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        clean_secs = seconds_text.strip();
        if not clean_secs.isdigit() {
            error = "Enter a whole number of seconds";
            return;
        }
        made: WorkoutSummary | None = None;
        made = await add_workout(name, int(clean_secs));
        if made is None {
            error = "Could not add workout";
            return;
        }
        error = "";
        name = "";
        seconds_text = "";
        await load();
    }

    <div>
        <h1>My workouts</h1>
        <form onSubmit={add}>
            <input
                value={name}
                placeholder="Workout name"
                onChange={lambda (e: ChangeEvent) { name = e.target.value; }}
            />
            <input
                value={seconds_text}
                placeholder="Seconds"
                onChange={lambda (e: ChangeEvent) { seconds_text = e.target.value; }}
            />
            <button type="submit">Add workout</button>
        </form>
        {<p>{error}</p> if error else None}
        <ul>
            {[<WorkoutRow workout={w} key={w.id} /> for w in workouts]}
        </ul>
        {<p>You have no workouts yet.</p> if not workouts else None}
    </div>
}
