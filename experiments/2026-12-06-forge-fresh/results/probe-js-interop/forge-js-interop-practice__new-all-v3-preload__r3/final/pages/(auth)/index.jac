import from "@jac/runtime" { Link }
import from store { Workout, add_workout, list_workouts, remove_workout }
import from ..components.Countdown { Countdown }

def:pub WorkoutLog -> JsxPage {
    has workouts: list[Workout] = [],
        name: str = "",
        duration: str = "",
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

        if not duration.strip() or not duration.strip().isdigit() {
            error = "Duration must be a valid number of seconds";
            return;
        }

        dur: int = int(duration.strip());
        if dur <= 0 {
            error = "Duration must be greater than 0";
            return;
        }

        made: Workout | None = None;
        made = await add_workout(name.strip(), dur);
        if made is None {
            error = "Failed to add workout";
            return;
        }

        name = "";
        duration = "";
        await load();
    }

    async def delete_workout(id: str) {
        await remove_workout(id);
        await load();
    }

    has_workouts: bool = len(workouts) > 0;

    <div>
        <style>{"""
            .container { max-width: 800px; margin: 0 auto; padding: 20px; }
            .add-form { background: #f5f5f5; padding: 20px; border-radius: 8px; margin-bottom: 30px; }
            .add-form h2 { margin-top: 0; }
            .form-group { display: flex; gap: 10px; flex-wrap: wrap; }
            .form-group input { padding: 10px; border: 1px solid #ccc; border-radius: 4px; flex: 1; min-width: 150px; }
            .form-group button { padding: 10px 20px; background: #4CAF50; color: white; border: none; border-radius: 4px; cursor: pointer; font-weight: bold; }
            .form-group button:hover { background: #45a049; }
            .error { color: #d32f2f; margin: 10px 0 0 0; }
            .empty-msg { color: #666; }
            .workouts-list { list-style: none; padding: 0; }
            .workout-item { margin-bottom: 20px; }
            .delete-btn { margin-top: 10px; padding: 8px 16px; background: #f44336; color: white; border: none; border-radius: 4px; cursor: pointer; }
            .delete-btn:hover { background: #da190b; }
        """}</style>
        <div class="container">
            <h1>Workout Log</h1>

            <div class="add-form">
                <h2>Add New Workout</h2>
                <form onSubmit={add} class="form-group">
                    <input placeholder="Workout name (e.g., Running)" value={name}
                        onChange={lambda (e: ChangeEvent) { name = e.target.value; }}/>
                    <input placeholder="Duration (seconds)" value={duration}
                        onChange={lambda (e: ChangeEvent) { duration = e.target.value; }}/>
                    <button type="submit">Add</button>
                </form>
                {error and <p class="error">{error}</p>}
            </div>

            <h2>Your Workouts</h2>
            {not has_workouts and <p class="empty-msg">No workouts yet. Add one to get started!</p>}
            <ul class="workouts-list">
                {[
                    <li key={jid(w)} class="workout-item">
                        <Countdown name={w.name} duration={w.duration}/>
                        <button onClick={lambda { delete_workout(jid(w)); }} class="delete-btn">Delete</button>
                    </li>
                    for w in workouts
                ]}
            </ul>
        </div>
    </div>
}
