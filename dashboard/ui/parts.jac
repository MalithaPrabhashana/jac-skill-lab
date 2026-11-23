"""Small shared pieces of the dashboard UI."""

import from "react-markdown" { default as ReactMarkdown }
import from "remark-gfm" { default as remarkGfm }

def:pub StatusPill(status: str) -> JsxElement {
    isScore = status.startswith("checks ");
    nums = status.replace("checks ", "").split("/") if isScore else [];
    full = isScore and len(nums) == 2 and nums[0] == nums[1] and nums[1] != "0";
    cls = ("pill-pass" if full else ("pill-fail" if isScore and nums[0] == "0" else "pill-open")) if isScore else "pill-" + status.replace(" ", "-");
    <span className={"pill " + cls}>{(nums[0] + " of " + nums[1] + " checks" if len(nums) == 2 else status) if isScore else status}</span>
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
    "discover": "Find areas", "tests": "Write tests", "probe": "Try today's skills", "pick": "Pick the gap",
    "exam": "Write the exam", "tune": "Write the skill", "final": "Final exam", "report": "Report"
},
STEP_TEXT: dict[str, str] = {
    "discover": "An agent lists what users might ask Jac for.",
    "tests": "A user-style request, a working app and broken apps per area. A judge agent must pass the first and catch the rest.",
    "probe": "3 student agents build each app with the current skills; judge agents use each app.",
    "pick": "The area whose apps worked least.",
    "exam": "A hidden exam for that area: a second request the tuner never sees.",
    "tune": "A tuner agent writes a skill from what went wrong; students retry.",
    "final": "Today's skills vs the new skill on the hidden exam.",
    "report": "A scorecard and one question: add the skill?"
},
TEST_WORDS: dict[str, str] = {
    "passed": "ready", "writing": "writing", "checking": "checking",
    "skipped": "skipped", "waiting": "not started"
};

def:pub Tick -> JsxElement {
    <svg aria-hidden="true" width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round"><path d="M5 12l5 5 9-10"></path></svg>
}

"""Minutes as "7 min" or "1 h 12 min"."""
def:pub dur(m: int) -> str {
    if m < 60 {
        return str(m) + " min";
    }
    return str(m // 60) + " h " + str(m % 60) + " min";
}

"""4960 as "4,960"."""
def:pub fmtInt(n: int) -> str {
    t = str(n);
    out = "";
    while len(t) > 3 {
        out = "," + t[len(t) - 3:] + out;
        t = t[:len(t) - 3];
    }
    return t + out;
}

"""True when a string starts with a digit (client code has no str.isdigit)."""
def:pub startsNum(s: str) -> bool {
    return len(s) > 0 and s[:1] >= "0" and s[:1] <= "9";
}
