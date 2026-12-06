import from store { WorkoutSummary, add_workout, list_workouts }

def:pub WorkoutRow(workout: WorkoutSummary) -> JsxElement {
    has running: bool = False,
        finished: bool = False,
        renderTick: float = 0,
        timerRef: Ref[any] = Ref(None),
        remainingRef: Ref[int] = Ref(0);

    def start {
        if running {
            return;
        }
        running = True;
        finished = False;
        remainingRef.current = workout.seconds;
        timerRef.current = setInterval(lambda { tick(); }, 1000);
    }

    def tick {
        nxt = remainingRef.current - 1;
        remainingRef.current = nxt;
        if nxt <= 0 {
            remainingRef.current = 0;
            running = False;
            finished = True;
            if timerRef.current {
                clearInterval(timerRef.current);
            }
        }
        renderTick = Date.now();
    }

    status: str = "Done!" if finished else (f"{remainingRef.current}s left" if running else "Not started");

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
