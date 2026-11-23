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

    <div>
        <h2>Test library</h2>
        <p className="muted" style={{"maxWidth": "760px"}}>Every area that has tests on disk, from earlier hand-run experiments and from forge runs (marked). Practice tasks are used while a skill is written; final-exam tasks are kept away from the agent that writes the skill, and are shown here for people.</p>
        <div className="cards">
            {[
                <a key={a.name} href={"#/area/" + a.name} className="card clickable cardlink">
                    <strong>{a.name.replace("forge-", "")}</strong>{(<span className="pill" style={{"marginLeft": "8px"}}>from a forge run</span>) if a.name.startswith("forge-") else None}
                    <p className="small">{str(a.explore) + " free-form job" + ("" if a.explore == 1 else "s") + " · " + str(a.tuning) + " practice task" + ("" if a.tuning == 1 else "s") + " · " + str(a.heldout) + " final-exam task" + ("" if a.heldout == 1 else "s")}</p>
                    <p className="small muted">{("Skill versions: " + ", ".join(a.versions)) if len(a.versions) > 0 else "No skill written yet"}</p>
                </a>
                for a in items if a.explore + a.tuning + a.heldout + len(a.versions) > 0
            ]}
        </div>
    </div>
}

def:pub AreaView(area: str, tick: int) -> JsxElement {
    has data: AreaDetail = AreaDetail(),
        kind: str = "tuning";

    async can with [area, tick] entry {
        data = await get_area(area, tick);
    }

    tasks = [t for t in data.tasks if t.kind == kind];

    <div>
        <h2>{area}</h2>
        {[<Doc key={d.name} name={d.name} text={d.text} note={doc_note(d.name)}/> for d in data.docs]}
        <h3>Tasks</h3>
        <div className="filters">
            {[
                <button key={k} className={"tab" + (" active" if kind == k else "")} onClick={lambda { kind = k; }}>
                    {"practice" if k == "tuning" else ("final exam" if k == "heldout" else k)}
                </button>
                for k in ["explore", "tuning", "heldout", "stress"]
            ]}
        </div>
        {[
            <details key={t.name} className="doc">
                <summary>{t.name}</summary>
                <Markdown text={t.prompt}/>
                {(<details><summary>Hidden grader</summary><pre className="code">{t.grader}</pre></details>) if t.grader else None}
            </details>
            for t in tasks
        ]}
        <h3>Skill versions</h3>
        {[
            <details key={s.name} className="doc">
                <summary>{s.name + " · " + str(s.words) + " words"}{(<span className="muted small">{"  same text as " + s.same_as}</span>) if s.same_as else None}</summary>
                <Markdown text={s.text}/>
            </details>
            for s in data.skills
        ]}
    </div>
}
