"""Test library: each area's purpose, where it was tested and with what result, its tasks, and
every skill version."""

import from models { AreaSummary, AreaDetail, TaskInfo, SkillVersion, AreaUse }
import from api { list_areas, get_area }
import from .parts { Doc, Markdown, startsNum }

glob KIND_WORDS: dict[str, str] = {"tuning": "practice", "heldout": "final exam", "explore": "free-form", "stress": "stress"},
     KIND_TEXT: dict[str, str] = {
         "tuning": "Practice tests: the skill writer sees these and their results.",
         "heldout": "Final exams: hidden from the skill writer, used to judge a skill fairly.",
         "explore": "Free-form jobs with no grader, to see where students stumble.",
         "stress": "Long or unusual jobs that push the skills harder."
     };

def:pub doc_title(name: str) -> str {
    if name == "AREA.md" {
        return "About this area";
    } elif name == "findings.md" {
        return "What students got wrong";
    } elif name == "skills/HISTORY.md" {
        return "How the skill changed, and why";
    }
    return name;
}

"""The first sentence of a task's request, for its one-line summary."""
def:pub firstSentence(text: str) -> str {
    t = " ".join(text.replace("`", "").split());
    cut = t.find(". ");
    t = t[:cut + 1] if cut > 0 and cut < 200 else t;
    return t[:197] + "..." if len(t) > 200 else t;
}

def:pub checkCount(t: TaskInfo) -> int {
    return len([c for c in t.checklist.splitlines() if startsNum(c.strip())]);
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
        <p className="small muted">Each area is one part of Jac. It holds the tests students are judged on and every version of the area's skill. Open an area for its tests and the experiments that used them.</p>
        <div className="cards">
            {[
                <a key={a.name} href={"#/area/" + a.name} className="card clickable cardlink area-card">
                    <div className="card-head">
                        <strong>{a.name.replace("forge-", "")}</strong>
                        <span>
                            {(<span className="pill pill-done" title={"The skill package uses " + a.in_package}>{"in package · " + a.in_package}</span>) if a.in_package else None}
                            {(<span className="pill" style={{"marginLeft": "6px"}} title="Written by a forge run">made by a run</span>) if a.name.startswith("forge-") else None}
                        </span>
                    </div>
                    <p className="area-about">{a.about if a.about else "No description yet."}</p>
                    <div className="area-stats small">
                        <span><b>{a.tuning}</b>{" practice"}</span>
                        <span><b>{a.heldout}</b>{" exam"}</span>
                        <span><b>{a.explore}</b>{" free-form"}</span>
                        <span><b>{len(a.versions)}</b>{" skill versions"}</span>
                        <span><b>{a.uses}</b>{" experiment" if a.uses == 1 else " experiments"}</span>
                    </div>
                </a>
                for a in shown
            ]}
        </div>
    </div>
}

def:pub UseRow(u: AreaUse) -> JsxElement {
    <tr>
        <td className="mono" style={{"whiteSpace": "nowrap"}}><a className="rowlink" href={("#/forge/" if u.forge else "#/exp/") + u.exp}>{u.exp}</a></td>
        <td className="mono">{u.runs}</td>
        <td className="q small">{u.note if u.note else "-"}</td>
    </tr>
}

def:pub TaskCard(t: TaskInfo, open: bool) -> JsxElement {
    n = checkCount(t);
    <details className="doc task-card" open={open}>
        <summary>
            <span className="task-name mono">{t.name}</span>
            <span className="small muted task-gist">{firstSentence(t.prompt)}</span>
            {(<span className="pill">{str(n) + " checks"}</span>) if n > 0 else None}
        </summary>
        <div className="label" style={{"marginTop": "10px"}}>What the user asks for</div>
        <p className="askbox">{t.prompt.replace("\n", " ").replace("`", "")}</p>
        {(<div><div className="label" style={{"marginTop": "12px"}}>What the judge checks in the browser</div><ol className="list checklist">{[<li key={str(i)}>{c.strip().split(". ", 1)[-1].replace("`", "")}</li> for (i, c) in enumerate(t.checklist.splitlines()) if startsNum(c.strip())]}</ol></div>) if t.checklist else None}
        {(<div><div className="label" style={{"marginTop": "12px"}}>Broken apps the judge must catch</div><div className="chips">{[<span key={b} className="chip">{b.replace("-", " ")}</span> for b in t.broken]}</div></div>) if len(t.broken) > 0 else None}
        {(<details><summary className="small">Grader tests</summary><pre className="code">{t.grader}</pre></details>) if t.grader else None}
    </details>
}

def:pub AreaView(area: str, tick: int, initTask: str = "") -> JsxElement {
    has data: AreaDetail = AreaDetail(),
        kind: str = "",
        jumped: str = "",
        loaded: bool = False;

    async can with [area, tick] entry {
        data = await get_area(area, tick);
        loaded = True;
        if initTask and jumped != initTask {
            for t in data.tasks {
                if t.name == initTask {
                    kind = t.kind;
                    jumped = initTask;
                }
            }
        }
    }

    kinds = [k for k in ["heldout", "tuning", "explore", "stress"] if len([t for t in data.tasks if t.kind == k]) > 0];
    cur = kind if kind in kinds else (kinds[0] if len(kinds) > 0 else "");
    tasks = [t for t in data.tasks if t.kind == cur];
    live = [s for s in data.skills if s.live];

    <div>
        <h2>{area.replace("forge-", "")}</h2>
        {(<p className="muted">Loading...</p>) if not loaded else None}
        {(<p className="area-lead">{data.about}</p>) if data.about else None}
        <div className="area-stats small" style={{"marginBottom": "6px"}}>
            {[<span key={k}><b>{len([t for t in data.tasks if t.kind == k])}</b>{" " + KIND_WORDS.get(k, k)}</span> for k in ["tuning", "heldout", "explore"]]}
            <span><b>{len(data.skills)}</b>{" skill versions"}</span>
            {(<span className="pill pill-done">{"in the package: " + ", ".join([s.name for s in live])}</span>) if len(live) > 0 else (<span className="pill">no skill in the package</span>)}
        </div>

        <h3>Tested in</h3>
        {(<p className="muted small">No experiment has run this area's tasks yet.</p>) if loaded and len(data.uses) == 0 else None}
        {(<div className="tablebox"><table>
            <thead><tr><th>Experiment</th><th>Runs</th><th>Result</th></tr></thead>
            <tbody>{[<UseRow key={u.exp} u={u}/> for u in data.uses]}</tbody>
          </table></div>) if len(data.uses) > 0 else None}

        <h3>Tests</h3>
        <div className="filters">
            {[
                <button key={k} className={"tab" + (" active" if cur == k else "")} onClick={lambda { kind = k; }}>
                    {KIND_WORDS.get(k, k) + " (" + str(len([t for t in data.tasks if t.kind == k])) + ")"}
                </button>
                for k in kinds
            ]}
        </div>
        {(<p className="small muted">{KIND_TEXT.get(cur, "")}</p>) if cur else None}
        {(<p className="muted">No tests for this area yet.</p>) if loaded and len(kinds) == 0 else None}
        {[<TaskCard key={t.name} t={t} open={t.name == initTask}/> for t in tasks]}

        <h3>Skill versions</h3>
        <p className="small muted">Newest first. The package is the set of skills students get by default.</p>
        {(<p className="muted">No skill written for this area yet.</p>) if loaded and len(data.skills) == 0 else None}
        {[
            <details key={s.name} className="doc">
                <summary>{s.name + " · " + str(s.words) + " words"}{(<span className="pill pill-done" style={{"marginLeft": "8px"}}>in the package</span>) if s.live else None}{(<span className="muted small">{"  (same text as " + s.same_as + ")"}</span>) if s.same_as else None}</summary>
                <Markdown text={s.text}/>
            </details>
            for s in data.skills
        ]}

        {(<h3>Notes</h3>) if len(data.docs) > 0 else None}
        {[<Doc key={d.name} name={doc_title(d.name)} text={d.text} note={d.name}/> for d in data.docs]}
    </div>
}
