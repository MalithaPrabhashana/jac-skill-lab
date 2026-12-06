import from "@jac/runtime" { useNavigate, jacIsLoggedIn }
import from store { Workout, add_workout, list_workouts, delete_workout }

def:pub DashboardPage -> JsxPage {
    has workouts: list[Workout] = [],
        workoutName: str = "",
        workoutDuration: str = "",
        error: str = "",
        activeCountdowns: dict[str, int] = {};

    nav = useNavigate();

    can with entry {
        if not jacIsLoggedIn() {
            nav("/login");
        } else {
            load();
        }
    }

    async def load {
        workouts = await list_workouts();
    }

    async def addWorkout(e: FormEvent) {
        e.preventDefault();
        if not workoutName.strip() or not workoutDuration.strip().isdigit() {
            error = "Please enter valid name and duration";
            return;
        }
        dur: int = int(workoutDuration.strip());
        made: Workout | None = None;
        made = await add_workout(workoutName, dur);
        if made is None {
            error = "Failed to add workout";
            return;
        }
        error = "";
        workoutName = "";
        workoutDuration = "";
        await load();
    }

    async def removeWorkout(id: str) {
        await delete_workout(id);
        activeCountdowns.pop(id, None);
        await load();
    }

    def startCountdown(id: str, duration: int) {
        activeCountdowns[id] = duration;
        setInterval(lambda {
            if id in activeCountdowns and activeCountdowns[id] > 0 {
                activeCountdowns[id] = activeCountdowns[id] - 1;
            }
        }, 1000);
    }

    def restartCountdown(id: str, duration: int) {
        if id in activeCountdowns {
            activeCountdowns.pop(id);
        }
        startCountdown(id, duration);
    }

    def stopCountdown(id: str) {
        activeCountdowns.pop(id, None);
    }

    def getCountdownTime(id: str) -> int {
        return activeCountdowns.get(id, -1);
    }

    def formatTime(seconds: int) -> str {
        mins: int = seconds // 60;
        secs: int = seconds % 60;
        return f"{mins}:{secs:02d}";
    }

    <div style={dict(padding="20px", maxWidth="800px", margin="0 auto")}>
        <div style={dict(backgroundColor="white", padding="20px", borderRadius="8px", marginBottom="20px", boxShadow="0 2px 4px rgba(0,0,0,0.1)")}>
            <h2>Add Workout</h2>
            <form onSubmit={addWorkout} style={dict(display="flex", gap="10px", flexWrap="wrap")}>
                <input placeholder="Workout name" value={workoutName}
                    onChange={lambda (e: ChangeEvent) { workoutName = e.target.value; }}
                    style={dict(padding="10px", border="1px solid #ddd", borderRadius="4px", flex="1", minWidth="150px")}/>
                <input placeholder="Duration (seconds)" value={workoutDuration}
                    onChange={lambda (e: ChangeEvent) { workoutDuration = e.target.value; }}
                    style={dict(padding="10px", border="1px solid #ddd", borderRadius="4px", width="150px")}/>
                <button type="submit"
                    style={dict(padding="10px 20px", backgroundColor="#4CAF50", color="white", border="none", borderRadius="4px", cursor="pointer")}>
                    Add Workout
                </button>
            </form>
            {error and <p style={dict(color="red", marginTop="10px")}>{error}</p>}
        </div>

        {len(workouts) == 0 and <p style={dict(textAlign="center", color="#666")}>No workouts yet. Add one to get started!</p>}

        <div style={dict(display="flex", flexDirection="column", gap="12px")}>
            {[
                <div key={jid(w)} style={dict(backgroundColor="white", padding="16px", borderRadius="8px", boxShadow="0 2px 4px rgba(0,0,0,0.1)")}>
                    <div style={dict(display="flex", justifyContent="space-between", alignItems="center", marginBottom="12px")}>
                        <div>
                            <h3 style={dict(margin="0 0 4px 0")}>{w.name}</h3>
                            <p style={dict(margin="0", color="#666", fontSize="14px")}>Total: {formatTime(w.duration)}</p>
                        </div>
                        <button onClick={lambda { removeWorkout(jid(w)); }}
                            style={dict(padding="8px 12px", backgroundColor="#ff6b6b", color="white", border="none", borderRadius="4px", cursor="pointer")}>
                            Delete
                        </button>
                    </div>
                    <div style={dict(display="flex", gap="10px", alignItems="center")}>
                        {<button onClick={lambda { startCountdown(jid(w), w.duration); }}
                            style={dict(padding="10px 16px", backgroundColor="#2196F3", color="white", border="none", borderRadius="4px", cursor="pointer")}>
                            Start Countdown
                        </button> if getCountdownTime(jid(w)) == -1 else <div style={dict(display="flex", gap="10px", alignItems="center", flex="1")}>
                            <div style={dict(fontSize="32px", fontWeight="bold", fontFamily="monospace", color="#2196F3", minWidth="80px")}>
                                {formatTime(getCountdownTime(jid(w)))}
                            </div>
                            {<button onClick={lambda { stopCountdown(jid(w)); }}
                                style={dict(padding="10px 16px", backgroundColor="#ff9800", color="white", border="none", borderRadius="4px", cursor="pointer")}>
                                Stop
                            </button> if getCountdownTime(jid(w)) > 0 else <button onClick={lambda { restartCountdown(jid(w), w.duration); }}
                                style={dict(padding="10px 16px", backgroundColor="#4CAF50", color="white", border="none", borderRadius="4px", cursor="pointer")}>
                                Restart
                            </button>}
                        </div>}
                    </div>
                </div>
                for w in workouts
            ]}
        </div>
    </div>
}
