"""Small shared pieces of the dashboard UI."""

import from "react-markdown" { default as ReactMarkdown }
import from "remark-gfm" { default as remarkGfm }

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

def:pub money(x: float) -> str {
    return f"${x:.2f}";
}

"""Markdown with GitHub tables; a leading front-matter block (skills) is shown as code."""
def:pub Markdown(text: str) -> JsxElement {
    front = "";
    body = text;
    if text.startswith("---\n") {
        segs = text.split("\n---");
        if len(segs) > 1 {
            front = segs[0].replace("---\n", "");
            body = "\n---".join(segs[1:]);
        }
    }
    <div className="md">
        {(<pre className="front">{front}</pre>) if front else None}
        <ReactMarkdown remarkPlugins={[remarkGfm]}>{body}</ReactMarkdown>
    </div>
}

def:pub Doc(name: str, text: str, note: str = "") -> JsxElement {
    <details className="doc">
        <summary>{name}{(<span className="muted small">{"  " + note}</span>) if note else None}</summary>
        <Markdown text={text}/>
    </details>
}
