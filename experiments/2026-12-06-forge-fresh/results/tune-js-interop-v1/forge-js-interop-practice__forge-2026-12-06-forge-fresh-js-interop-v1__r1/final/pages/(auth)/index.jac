import from store { Workout, add_workout, ListWorkouts, delete_workout }
import from .components.WorkoutTimer { WorkoutTimer }

def:pub IndexPage -> JsxPage {
    has workouts: list[Workout] = [],
        name: str = "",
        seconds: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        res = root spawn ListWorkouts();
        workouts = res.reports;
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        if not name.strip() or not seconds.strip().isdigit() {
            error = "Name and positive seconds required";
            return;
        }
        sec: int = int(seconds.strip());
        if sec <= 0 {
            error = "Seconds must be positive";
            return;
        }
        made: Workout | None = None;
        made = await add_workout(name, sec);
        if made is None {
            error = "Failed to add workout";
            return;
        }
        error = "";
        name = "";
        seconds = "";
        await load();
    }

    async def remove(id: str) {
        await delete_workout(id);
        await load();
    }

    <div>
        <div style={{"maxWidth": "600px", "margin": "0 auto"}}>
            <form onSubmit={add} style={{"marginBottom": "30px", "padding": "20px", "background": "#f0f0f0", "borderRadius": "8px"}}>
                <div style={{"marginBottom": "15px"}}>
                    <input placeholder="Workout name" value={name}
                        onChange={lambda (e: ChangeEvent) { name = e.target.value; }}
                        style={{"width": "100%", "padding": "10px", "boxSizing": "border-box", "border": "1px solid #ccc", "borderRadius": "4px", "marginBottom": "10px"}}/>
                    <input placeholder="Duration in seconds" value={seconds}
                        onChange={lambda (e: ChangeEvent) { seconds = e.target.value; }}
                        style={{"width": "100%", "padding": "10px", "boxSizing": "border-box", "border": "1px solid #ccc", "borderRadius": "4px"}}/>
                </div>
                <button type="submit" style={{"width": "100%", "padding": "10px", "background": "#4c6ef5", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    Add Workout
                </button>
            </form>
            {error and <p style={{"color": "#ff6b6b", "marginBottom": "15px"}}>{error}</p>}
            {len(workouts) == 0 and <p style={{"textAlign": "center", "color": "#666"}}>No workouts yet. Add one above!</p>}
            {[
                <WorkoutTimer key={jid(w)} id={jid(w)} name={w.name} duration={w.duration} onDelete={lambda (id: str) { remove(id); }}/>
                for w in workouts
            ]}
        </div>
    </div>
}
