import from store { Workout, add_workout, list_workouts, remove_workout }
import from components.WorkoutItem { WorkoutItem }

def:pub IndexPage -> JsxPage {
    has workouts: list[Workout] = [],
        name: str = "",
        duration_str: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        workouts = await list_workouts();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        error = "";

        if not name.strip() {
            error = "Workout name is required";
            return;
        }

        if not duration_str.strip().isdigit() {
            error = "Duration must be a positive number";
            return;
        }

        dur: int = int(duration_str.strip());
        if dur <= 0 {
            error = "Duration must be greater than zero";
            return;
        }

        made: Workout | None = None;
        made = await add_workout(name, dur);
        if made is None {
            error = "Failed to add workout";
            return;
        }

        name = "";
        duration_str = "";
        await load();
    }

    async def delete_workout(workout_id: str) {
        await remove_workout(workout_id);
        await load();
    }

    <div style={{"maxWidth": "800px", "margin": "0 auto"}}>
        <h1>My Workouts</h1>

        <div style={{"backgroundColor": "#f5f5f5", "padding": "15px", "borderRadius": "4px", "marginBottom": "20px"}}>
            <h2 style={{"marginTop": "0"}}>Add Workout</h2>
            <form onSubmit={add} style={{"display": "flex", "gap": "10px", "flexWrap": "wrap"}}>
                <input placeholder="Workout name" value={name}
                    onChange={lambda (e: ChangeEvent) { name = e.target.value; }}
                    style={{"padding": "8px", "flex": "1", "minWidth": "150px"}}/>
                <input placeholder="Duration (seconds)" value={duration_str}
                    onChange={lambda (e: ChangeEvent) { duration_str = e.target.value; }}
                    style={{"padding": "8px", "width": "150px"}}/>
                <button type="submit" style={{"padding": "8px 16px", "cursor": "pointer", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px"}}>Add</button>
            </form>
            {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
        </div>

        <div>
            {len(workouts) == 0 and <p style={{"color": "#999"}}>No workouts yet. Add one above!</p>}
            {[
                <WorkoutItem
                    key={jid(w)}
                    workout_id={jid(w)}
                    name={w.name}
                    duration_seconds={w.duration_seconds}
                    onDelete={lambda (id: str) { delete_workout(id); }}
                />
                for w in workouts
            ]}
        </div>
    </div>
}
