def:pub WorkoutTimer(id: str, name: str, duration: int, onDelete: Callable[[str], None]) -> JsxElement {
    has remaining: int = duration,
        running: bool = False,
        finished: bool = False,
        timer_id: float | None = None;

    def start {
        if running { return; }
        if timer_id is not None { clearInterval(timer_id); }
        running = True;
        finished = False;
        remaining = duration;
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

    def stop {
        if timer_id is not None { clearInterval(timer_id); }
        running = False;
        remaining = duration;
        finished = False;
    }

    status: str = "Done!" if finished else (f"{remaining}s" if running else f"{duration}s");

    <div style={{"padding": "15px", "marginBottom": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "display": "flex", "justifyContent": "space-between", "alignItems": "center", "background": "#f9f9f9"}}>
        <div>
            <p style={{"margin": "0 0 5px 0", "fontWeight": "bold"}}>{name}</p>
            <p style={{"margin": "0", "fontSize": "24px", "fontWeight": "bold", "color": "#4c6ef5"}}>{status}</p>
        </div>
        <div style={{"display": "flex", "gap": "8px"}}>
            {not running and not finished and
                <button onClick={lambda { start(); }} style={{"padding": "8px 16px", "background": "#51cf66", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    Start
                </button>
            }
            {running and
                <button onClick={lambda { stop(); }} style={{"padding": "8px 16px", "background": "#ffa94d", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    Stop
                </button>
            }
            {finished and
                <button onClick={lambda { start(); }} style={{"padding": "8px 16px", "background": "#51cf66", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    Restart
                </button>
            }
            <button onClick={lambda { onDelete(id); }} style={{"padding": "8px 16px", "background": "#ff6b6b", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                Delete
            </button>
        </div>
    </div>
}
