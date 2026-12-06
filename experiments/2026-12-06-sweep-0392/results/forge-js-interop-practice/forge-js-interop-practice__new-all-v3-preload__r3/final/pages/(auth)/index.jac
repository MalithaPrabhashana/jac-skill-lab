import from "@jac/runtime" { useNavigate }
import from store { Workout, add_workout, list_workouts, remove_workout }
import from .components.WorkoutItem { WorkoutItem }

def:pub WorkoutsPage -> JsxPage {
    has workouts: list[Workout] = [],
        name: str = "",
        seconds: str = "",
        error: str = "";

    nav = useNavigate();

    can with entry { load(); }

    async def load {
        workouts = await list_workouts();
    }

    async def addWorkout(e: FormEvent) {
        e.preventDefault();
        error = "";

        if not name.strip() {
            error = "Workout name is required";
            return;
        }

        if not seconds.strip().isdigit() {
            error = "Seconds must be a number";
            return;
        }

        sec: int = int(seconds.strip());
        if sec <= 0 {
            error = "Seconds must be greater than 0";
            return;
        }

        made: Workout | None = None;
        made = await add_workout(name, sec);
        if made is None {
            error = "Failed to add workout";
            return;
        }

        name = "";
        seconds = "";
        await load();
    }

    async def removeWorkout(workoutId: str) {
        result: bool = False;
        result = await remove_workout(workoutId);
        if result {
            await load();
        }
    }

    <div>
        <h1>Workout Log</h1>

        <div style={{ backgroundColor: "#f9f9f9", padding: "15px", borderRadius: "5px", marginBottom: "20px" }}>
            <h2 style={{ marginTop: 0 }}>Add Workout</h2>
            <form onSubmit={addWorkout} style={{ display: "flex", gap: "10px", flexWrap: "wrap", alignItems: "flex-end" }}>
                <div style={{ flex: 1, minWidth: "150px" }}>
                    <label style={{ display: "block", marginBottom: "5px", fontWeight: "bold" }}>Workout Name</label>
                    <input
                        placeholder="e.g., Running"
                        value={name}
                        onChange={lambda (e: ChangeEvent) { name = e.target.value; }}
                        style={{ width: "100%", padding: "8px", boxSizing: "border-box", borderRadius: "4px", border: "1px solid #ccc" }}
                    />
                </div>
                <div style={{ flex: 1, minWidth: "150px" }}>
                    <label style={{ display: "block", marginBottom: "5px", fontWeight: "bold" }}>Duration (seconds)</label>
                    <input
                        placeholder="e.g., 300"
                        value={seconds}
                        onChange={lambda (e: ChangeEvent) { seconds = e.target.value; }}
                        style={{ width: "100%", padding: "8px", boxSizing: "border-box", borderRadius: "4px", border: "1px solid #ccc" }}
                    />
                </div>
                <button
                    type="submit"
                    style={{ padding: "8px 15px", backgroundColor: "#4CAF50", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>
                    Add
                </button>
            </form>
            {error and <p style={{ color: "red", marginTop: "10px" }}>{error}</p>}
        </div>

        <div>
            <h2>Your Workouts</h2>
            {len(workouts) == 0 and <p style={{ color: "#666" }}>No workouts yet. Add one above!</p>}
            {[
                <WorkoutItem
                    key={jid(w)}
                    workout={w}
                    onRemove={removeWorkout}
                />
                for w in workouts
            ]}
        </div>
    </div>
}
