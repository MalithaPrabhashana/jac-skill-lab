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

"""The eight steps of a forge run, in the words every page uses."""
glob STEP_NAMES: dict[str, str] = {
    "discover": "Find the areas of Jac",
    "tests": "Write a test for each area",
    "probe": "Try today's skills",
    "pick": "Pick the weakest area",
    "exam": "Write a sealed final exam",
    "tune": "Write a skill for it",
    "final": "Run the final exam",
    "report": "Report and ask you"
},
STEP_TEXT: dict[str, str] = {
    "discover": "An agent reads Jac and lists what a user might ask for.",
    "tests": "Each test is a request in a user's words plus a working app and broken apps. It counts only if a judge agent passes the working app and catches the broken ones.",
    "probe": "Three student agents build each app using the current skills. A judge agent then uses every app in a browser.",
    "pick": "The area whose apps worked least is where a skill is needed most.",
    "exam": "A second test for that area. The agent that writes the skill never sees it.",
    "tune": "A tuner agent reads what went wrong and writes a skill. Students try again, up to two rounds.",
    "final": "Current skills against the new skill, on the sealed exam.",
    "report": "A scorecard, and one question for a person: add this skill to the package?"
},
TEST_WORDS: dict[str, str] = {
    "passed": "test ready", "writing": "writing the test", "checking": "checking the test",
    "skipped": "no usable test, skipped", "waiting": "not started"
};

def:pub Tick -> JsxElement {
    <svg aria-hidden="true" width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round"><path d="M5 12l5 5 9-10"></path></svg>
}
