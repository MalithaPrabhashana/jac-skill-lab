def:pub WorkoutItem(
    workout_id: str,
    name: str,
    duration_seconds: int,
    onDelete: Callable[[str], None]
) -> JsxElement {
    has remaining: int = 0,
        running: bool = False,
        finished: bool = False,
        timer_id: float | None = None;

    def start {
        if running { return; }
        if timer_id is not None { clearInterval(timer_id); }
        running = True;
        finished = False;
        remaining = duration_seconds;
        timer_id = setInterval(lambda { tick(); }, 1000);
    }

    def tick {
        remaining = remaining - 1;
        if remaining <= 0 {
            remaining = 0;
            running = False;
            finished = True;
            if timer_id is not None { clearInterval(timer_id); }
        }
    }

    status: str = "Done!" if finished else (f"{remaining}s" if running else "Ready");

    <div style={{"border": "1px solid #ddd", "padding": "15px", "marginBottom": "10px", "borderRadius": "4px"}}>
        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
            <div>
                <h3 style={{"margin": "0 0 5px 0"}}>{name}</h3>
                <p style={{"margin": "0", "color": "#666", "fontSize": "14px"}}>Duration: {duration_seconds}s</p>
            </div>
            <div style={{"textAlign": "right"}}>
                <div style={{"fontSize": "24px", "fontWeight": "bold", "marginBottom": "10px"}}>
                    {status}
                </div>
                <button onClick={lambda { start(); }} style={{"padding": "8px 16px", "marginRight": "5px", "cursor": "pointer", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px"}}>
                    {"Restart" if finished else "Start"}
                </button>
                <button onClick={lambda { onDelete(workout_id); }} style={{"padding": "8px 16px", "cursor": "pointer", "backgroundColor": "#f44336", "color": "white", "border": "none", "borderRadius": "4px"}}>
                    Delete
                </button>
            </div>
        </div>
    </div>
}
