"""Skills: the package as a two-layer tree. Task skills (what users ask for) on top, area skills (how
Jac works) below, one curve per real link (a task skill that names an area skill). Click a skill to
see its details and text; its own links light up."""

import from models { SkillsView, SkillNode }
import from api { get_skills }
import from .parts { Markdown }

def:pub SkillsPage(tick: int) -> JsxElement {
    has v: SkillsView = SkillsView(),
        loaded: bool = False,
        sel: str = "",
        showText: bool = False;

    async can with [tick] entry {
        v = await get_skills(tick);
        loaded = True;
        if not sel and len(v.tasks) > 0 {
            sel = v.tasks[0].id;
        }
    }

    nT = len(v.tasks) if len(v.tasks) > 0 else 1;
    nA = len(v.areas) if len(v.areas) > 0 else 1;
    tx = {t.id: (i + 0.5) * 100 / nT for (i, t) in enumerate(v.tasks)};
    ax = {a.id: (i + 0.5) * 100 / nA for (i, a) in enumerate(v.areas)};
    pairs = [l.split(">") for l in v.links];
    linked = [p[1] for p in pairs if p[0] == sel] + [p[0] for p in pairs if p[1] == sel] + [sel];
    cur = None;
    for s in v.tasks + v.areas {
        if s.id == sel {
            cur = s;
        }
    }
    words = sum([s.words for s in v.tasks + v.areas]);

    <div>
        <div className="topbar">
            <div className="topbar-title"><h1>Skill package</h1><div className="topbar-sub">{str(len(v.tasks) + len(v.areas)) + " skills, " + str(words) + " words. A skill is a short instruction file an agent loads before writing Jac. A line means the task skill tells the agent to load that area skill."}</div></div>
        </div>
        {(<p className="page muted">Loading...</p>) if not loaded else None}
        {(<div className="hier">
            <div className="label hier-label">Task skills: what users ask for</div>
            <div className="hier-row" style={{"gridTemplateColumns": "repeat(" + str(nT) + ", minmax(0, 1fr))"}}>
                {[<div key={t.id} className="hier-cell">
                    <button className={"snode" + (" sel" if t.id == sel else "")} onClick={lambda { sel = t.id; showText = False; }}>
                        <span className="snode-name">{t.id}</span>
                        <span className="snode-meta">{t.version + "  " + str(t.words) + " words"}</span>
                    </button>
                  </div> for t in v.tasks]}
            </div>
            <div className="hier-mid"><span className="label hier-mid-label">Area skills: how Jac works</span>
            <svg viewBox="0 0 100 100" preserveAspectRatio="none" aria-hidden="true">
                {[<path key={l} d={"M " + str(tx.get(l.split(">")[0], 0)) + " 0 C " + str(tx.get(l.split(">")[0], 0)) + " 55, " + str(ax.get(l.split(">")[1], 0)) + " 45, " + str(ax.get(l.split(">")[1], 0)) + " 100"}
                        fill="none" stroke={"#B4BAC4" if sel in l.split(">") else "#262B33"} strokeWidth="1.3" vectorEffect="non-scaling-stroke"></path> for l in v.links]}
            </svg></div>
            <div className="hier-row" style={{"gridTemplateColumns": "repeat(" + str(nA) + ", minmax(0, 1fr))"}}>
                {[<div key={a.id} className="hier-cell">
                    <button className={"snode" + (" sel" if a.id == sel else "") + (" linked" if a.id in linked or sel in linked and a.id == sel else "") + (" cand" if a.status == "candidate" else "")} onClick={lambda { sel = a.id; showText = False; }}>
                        <span className="snode-name">{a.id}{(<span className="pill pill-candidate">new</span>) if a.status == "candidate" else None}</span>
                        <span className="snode-meta">{a.version + "  " + str(a.words) + " words"}</span>
                    </button>
                  </div> for a in v.areas]}
            </div>
          </div>) if loaded else None}

        {(<div className="skill-detail">
            <div style={{"flex": "1 1 320px"}}>
                <div style={{"display": "flex", "alignItems": "center", "gap": "8px"}}>
                    <h2 style={{"margin": "0", "fontSize": "16px"}}>{cur.id}</h2>
                    <span className="mono muted">{cur.version}</span>
                    <span className={"pill " + ("pill-candidate" if cur.status == "candidate" else "pill-done")}>{cur.status}</span>
                </div>
                <dl className="stats">
                    <div className="stat"><dt>Words</dt><dd>{cur.words}</dd></div>
                    <div className="stat"><dt>Layer</dt><dd>{cur.layer}</dd></div>
                    <div className="stat"><dt>{"Points to" if cur.layer == "task" else "Used by"}</dt><dd>{len(linked) - 1}</dd></div>
                </dl>
                <div className="label" style={{"marginTop": "14px"}}>{"Points to" if cur.layer == "task" else "Used by"}</div>
                <div style={{"display": "flex", "flexWrap": "wrap", "gap": "6px", "marginTop": "6px"}}>
                    {[<span key={x} className="chip">{x}</span> for x in linked if x != sel]}
                </div>
                <div className="label" style={{"marginTop": "14px"}}>Path</div>
                <div className="mono small" style={{"marginTop": "4px", "color": "var(--ink2)"}}>{cur.path}</div>
                <div className="actions"><button onClick={lambda { showText = not showText; }}>{"Hide skill" if showText else "Read skill"}</button></div>
            </div>
            <div style={{"flex": "2 1 460px"}}>
                {(<div className="card"><Markdown text={cur.text}/></div>) if showText else (<p className="muted small">Click "Read skill" to see the full text.</p>)}
            </div>
          </div>) if cur is not None else None}
    </div>
}
