import from store { Workout }

def:pub WorkoutItem(
    workout: Workout,
    onRemove: Callable[[str], None]
) -> JsxElement {
    has remaining: int = workout.seconds,
        isRunning: bool = False,
        intervalId: float = 0.0;

    def startTimer {
        if isRunning { return; }
        isRunning = True;
        intervalId = setInterval(lambda {
            if remaining > 0 {
                remaining = remaining - 1;
            } else {
                isRunning = False;
                if intervalId != 0.0 {
                    clearInterval(intervalId);
                    intervalId = 0.0;
                }
            }
        }, 1000);
    }

    def stopTimer {
        if intervalId != 0.0 {
            clearInterval(intervalId);
            intervalId = 0.0;
        }
        isRunning = False;
    }

    def resetTimer {
        stopTimer();
        remaining = workout.seconds;
    }

    def deleteWorkout {
        stopTimer();
        onRemove(jid(workout));
    }

    <div style={{
        border: "1px solid #ddd",
        padding: "15px",
        marginBottom: "10px",
        borderRadius: "5px"
    }}>
        <div style={{ marginBottom: "10px" }}>
            <h3 style={{ margin: "0 0 5px 0" }}>{workout.name}</h3>
            <div style={{ fontSize: "24px", fontWeight: "bold", fontFamily: "monospace" }}>
                {remaining}s
            </div>
        </div>
        <div style={{ display: "flex", gap: "8px", flexWrap: "wrap" }}>
            {<button onClick={lambda { startTimer(); }}
                style={{ padding: "8px 12px", cursor: "pointer", backgroundColor: "#4CAF50", color: "white", border: "none", borderRadius: "4px" }}>
                Start
            </button> if not isRunning else <button onClick={lambda { stopTimer(); }}
                style={{ padding: "8px 12px", cursor: "pointer", backgroundColor: "#ff9800", color: "white", border: "none", borderRadius: "4px" }}>
                Pause
            </button>}
            <button onClick={lambda { resetTimer(); }}
                style={{ padding: "8px 12px", cursor: "pointer", backgroundColor: "#2196F3", color: "white", border: "none", borderRadius: "4px" }}>
                Reset
            </button>
            <button onClick={lambda { deleteWorkout(); }}
                style={{ padding: "8px 12px", cursor: "pointer", backgroundColor: "#f44336", color: "white", border: "none", borderRadius: "4px" }}>
                Delete
            </button>
        </div>
    </div>
}
