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

"""claude-haiku-4-5-20251001 as "Haiku 4.5"."""
def:pub modelName(m: str) -> str {
    parts = m.replace("claude-", "").split("-");
    if len(parts) >= 2 and startsNum(parts[1]) {
        minor = ("." + parts[2]) if len(parts) > 2 and len(parts[2]) == 1 else "";
        return parts[0][:1].upper() + parts[0][1:] + " " + parts[1] + minor;
    }
    return m;
}

"""2026-11-25 as "25 Nov 2026"."""
def:pub niceDate(d: str) -> str {
    months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    p = d.split("-");
    if len(p) != 3 {
        return d;
    }
    m = int(p[1]);
    return str(int(p[2])) + " " + (months[m - 1] if m >= 1 and m <= 12 else p[1]) + " " + p[0];
}

"""The top of every report page: a title, where it came from, and one sentence of verdict."""
def:pub Hero(kicker: str, title: str, verdict: str, sub: str = "", verdictLabel: str = "Verdict") -> JsxElement {
    <header className="hero">
        <div className="hero-kicker">{kicker}</div>
        <h1 className="hero-title">{title}</h1>
        {(<div className="hero-verdict"><span className="hero-tag">{verdictLabel}</span><p>{verdict}</p></div>) if verdict else None}
        {(<p className="hero-sub">{sub}</p>) if sub else None}
    </header>
}

"""Key numbers in a row: each item is [value, label, note]."""
def:pub Tiles(items: list[list[str]]) -> JsxElement {
    <div className="kpis">
        {[<div key={it[1]} className="kpi"><div className="kpi-n">{it[0]}</div><div className="kpi-l">{it[1]}</div>{(<div className="kpi-s">{it[2]}</div>) if len(it) > 2 and it[2] else None}</div> for it in items]}
    </div>
}

"""A numbered section heading with an optional tag (e.g. "higher is better") and a hint line."""
def:pub Sec(n: int, title: str, hint: str = "", tag: str = "") -> JsxElement {
    <div className="sec">
        <div className="sec-row"><span className="sec-n">{str(n)}</span><h2 className="sec-title">{title}</h2>{(<span className="sec-tag">{tag}</span>) if tag else None}</div>
        {(<p className="sec-hint">{hint}</p>) if hint else None}
    </div>
}

"""A panel that folds away; closed unless `open`."""
def:pub Fold(title: str, count: str = "", open: bool = False, children: any = None) -> JsxElement {
    <details className="fold2" open={open}>
        <summary><span className="fold2-title">{title}</span>{(<span className="fold2-count">{count}</span>) if count else None}</summary>
        <div className="fold2-body">{children}</div>
    </details>
}
