"""Small shared pieces of the dashboard UI."""

def:pub StatusPill(status: str) -> JsxElement {
    <span className={"pill pill-" + status.replace(" ", "-")}>{status}</span>
}

def:pub Progress(done: int, live: int, planned: int) -> JsxElement {
    total = planned if planned > 0 else 1;
    done_pct = str(int(done * 100 / total)) + "%";
    live_pct = str(int(live * 100 / total)) + "%";
    <div className="progress">
        <div className="progress-done" style={{"width": done_pct}}></div>
        <div className="progress-live" style={{"width": live_pct}}></div>
    </div>
}

def:pub Doc(name: str, text: str) -> JsxElement {
    <details className="doc">
        <summary>{name}</summary>
        <pre>{text}</pre>
    </details>
}
