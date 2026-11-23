"""Areas: their tasks (explore, practice, final exam) and every skill version."""

import from models { AreaSummary, AreaDetail, TaskInfo, SkillVersion }
import from api { list_areas, get_area }
import from .parts { Doc, Markdown }

def:pub doc_note(name: str) -> str {
    if name == "AREA.md" {
        return "what the area covers and its levels";
    } elif name == "findings.md" {
        return "what students got wrong, with run counts";
    } elif name == "skills/HISTORY.md" {
        return "how each skill version changed, and why";
    }
    return "";
}

def:pub AreaList(tick: int, onOpen: any) -> JsxElement {
    has items: list[AreaSummary] = [];

    async can with [tick] entry {
        items = await list_areas(tick);
    }

    shown: list[AreaSummary] = [];
    for a in items {
        if a.explore + a.tuning + a.heldout + len(a.versions) == 0 {
            continue;
        }
        k = a.name.replace("forge-", "");
        i = 0;
        while i < len(shown) and shown[i].name.replace("forge-", "") <= k {
            i += 1;
        }
        shown.insert(i, a);
    }

    <div>
        <h2>Test library</h2>
        <p className="small muted">Each area has practice tests (the tuner sees them), final-exam tests (hidden from the tuner) and free-form tasks.</p>
        <div className="cards">
            {[
                <a key={a.name} href={"#/area/" + a.name} className="card clickable cardlink">
                    <strong>{a.name.replace("forge-", "")}</strong>{(<span className="pill" style={{"marginLeft": "8px"}} title="Written by a forge run">made by a run</span>) if a.name.startswith("forge-") else None}
                    <p className="small">{str(a.tuning) + " practice · " + str(a.heldout) + " exam · " + str(a.explore) + " free-form"}</p>
                    <p className="small muted">{("Skill versions: " + ", ".join(a.versions)) if len(a.versions) > 0 else "No skill yet"}</p>
                </a>
                for a in shown
            ]}
        </div>
    </div>
}

def:pub AreaView(area: str, tick: int, initTask: str = "") -> JsxElement {
    has data: AreaDetail = AreaDetail(),
        kind: str = "tuning",
        jumped: str = "";

    async can with [area, tick] entry {
        data = await get_area(area, tick);
        if initTask and jumped != initTask {
            for t in data.tasks {
                if t.name == initTask {
                    kind = t.kind;
                    jumped = initTask;
                }
            }
        }
    }

    tasks = [t for t in data.tasks if t.kind == kind];

    <div>
        <h2>{area.replace("forge-", "")}</h2>
        {[<Doc key={d.name} name={d.name} text={d.text} note={doc_note(d.name)}/> for d in data.docs]}
        <h3>Tasks</h3>
        <div className="filters">
            {[
                <button key={k} className={"tab" + (" active" if kind == k else "")} onClick={lambda { kind = k; }}>
                    {{"tuning": "practice", "heldout": "final exam", "explore": "free-form", "stress": "stress"}.get(k, k) + " (" + str(len([t for t in data.tasks if t.kind == k])) + ")"}
                </button>
                for k in ["explore", "tuning", "heldout", "stress"]
            ]}
        </div>
        {(<p className="muted">{"No " + {"tuning": "practice", "heldout": "final-exam", "explore": "free-form", "stress": "stress"}.get(kind, kind) + " tasks for this area."}</p>) if len(tasks) == 0 else None}
        {[
            <details key={t.name} className="doc" open={t.name == initTask}>
                <summary>{t.name}</summary>
                <div className="label" style={{"marginTop": "10px"}}>What the user asks for</div>
                <p className="askbox">{t.prompt.replace("\n", " ").replace("`", "")}</p>
                {(<div><div className="label" style={{"marginTop": "10px"}}>What the judge checks</div><ol className="list checklist">{[<li key={str(i)} className="small">{c.strip().split(". ", 1)[-1].replace("`", "")}</li> for (i, c) in enumerate(t.checklist.splitlines()) if c.strip() and c.strip()[0].isdigit()]}</ol></div>) if t.checklist else None}
                {(<p className="small muted">{"Broken apps the judge must catch: " + ", ".join(t.broken)}</p>) if len(t.broken) > 0 else None}
                {(<details><summary>Grader tests</summary><pre className="code">{t.grader}</pre></details>) if t.grader else None}
            </details>
            for t in tasks
        ]}
        <h3>Skill versions</h3>
        {(<p className="muted">No skill written for this area yet.</p>) if len(data.skills) == 0 else None}
        {[
            <details key={s.name} className="doc">
                <summary>{s.name + " · " + str(s.words) + " words"}{(<span className="pill pill-done" style={{"marginLeft": "8px"}}>in the package</span>) if s.live else None}{(<span className="muted small">{"  (same text as " + s.same_as + ")"}</span>) if s.same_as else None}</summary>
                <Markdown text={s.text}/>
            </details>
            for s in data.skills
        ]}
    </div>
}
