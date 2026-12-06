def:pub Countdown(name: str, duration: int) -> JsxElement {
    has remaining: int = duration,
        is_running: bool = False,
        interval_id: int | None = None;

    can with entry {
        remaining = duration;
    }

    def start_countdown {
        if is_running { return; }
        is_running = True;
        setInterval(lambda {
            if remaining > 0 {
                remaining = remaining - 1;
            }
            if remaining == 0 {
                is_running = False;
            }
        }, 1000);
    }

    def stop_countdown {
        is_running = False;
    }

    def reset_countdown {
        stop_countdown();
        remaining = duration;
    }

    def format_time(seconds: int) -> str {
        mins: int = seconds // 60;
        secs: int = seconds % 60;
        return f"{mins}:{secs:02d}";
    }

    is_complete: bool = remaining == 0 and not is_running;
    timer_class: str = "timer-complete" if is_complete else "timer";

    <div class="workout-card">
        <style>{"""
            .workout-card { padding: 15px; margin: 10px 0; border: 1px solid #ddd; border-radius: 8px; background: #f9f9f9; }
            .workout-info { display: flex; justify-content: space-between; align-items: center; }
            .workout-name { flex: 1; }
            .workout-name h3 { margin: 0 0 5px 0; }
            .timer { font-size: 32px; font-weight: bold; font-family: monospace; color: black; }
            .timer-complete { font-size: 32px; font-weight: bold; font-family: monospace; color: green; }
            .complete-msg { color: green; margin: 5px 0 0 0; font-weight: bold; }
            .button-group { display: flex; gap: 10px; flex-direction: column; }
            .btn { padding: 10px 20px; border: none; border-radius: 4px; cursor: pointer; font-weight: bold; color: white; }
            .btn-start { background: #4CAF50; }
            .btn-pause { background: #ff9800; }
            .btn-reset { background: #2196F3; }
            .btn:hover { opacity: 0.9; }
        """}</style>
        <div class="workout-info">
            <div class="workout-name">
                <h3>{name}</h3>
                <div class={timer_class}>
                    {format_time(remaining)}
                </div>
                {is_complete and <p class="complete-msg">Complete!</p>}
            </div>
            <div class="button-group">
                {not is_running and <button onClick={lambda { start_countdown(); }} class="btn btn-start">Start</button>}
                {is_running and <button onClick={lambda { stop_countdown(); }} class="btn btn-pause">Pause</button>}
                {remaining != duration and <button onClick={lambda { reset_countdown(); }} class="btn btn-reset">Reset</button>}
            </div>
        </div>
    </div>
}
