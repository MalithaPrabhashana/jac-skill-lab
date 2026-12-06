import from store { WorkoutSummary, add_workout, list_workouts }

def:pub WorkoutRow(workout: WorkoutSummary, status: str, on_start: Callable[[str, int], None]) -> JsxElement {
    <li>
        <span>{workout.name} - {workout.seconds}s</span>
        <button onClick={lambda { on_start(workout.id, workout.seconds); }}>Start</button>
        <span>{status}</span>
    </li>
}

def:pub WorkoutsPage -> JsxPage {
    has workouts: list[WorkoutSummary] = [],
        name: str = "",
        seconds_text: str = "",
        error: str = "",
        active_id: str = "",
        running: bool = False,
        finished_id: str = "",
        renderTick: float = 0,
        timerRef: Ref[any] = Ref(None),
        remainingRef: Ref[int] = Ref(0);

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

    def start_timer(wid: str, total: int) {
        if timerRef.current {
            clearInterval(timerRef.current);
        }
        active_id = wid;
        running = True;
        finished_id = "";
        remainingRef.current = total;
        timerRef.current = setInterval(lambda { tick(); }, 1000);
    }

    def tick {
        nxt = remainingRef.current - 1;
        remainingRef.current = nxt;
        if nxt <= 0 {
            remainingRef.current = 0;
            running = False;
            finished_id = active_id;
            if timerRef.current {
                clearInterval(timerRef.current);
            }
        }
        renderTick = Date.now();
    }

    def status_for(wid: str) -> str {
        if wid == active_id and running {
            return f"{remainingRef.current}s left";
        }
        if wid == finished_id {
            return "Done!";
        }
        return "Not started";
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
            {[<WorkoutRow
                workout={w}
                key={w.id}
                status={status_for(w.id)}
                on_start={lambda (wid: str, secs: int) { start_timer(wid, secs); }}
            /> for w in workouts]}
        </ul>
        {<p>You have no workouts yet.</p> if not workouts else None}
    </div>
}
