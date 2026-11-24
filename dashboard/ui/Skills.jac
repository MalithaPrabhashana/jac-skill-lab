"""Skills: the package as a two-layer tree. Task skills (what users ask for) on top, area skills (how
Jac works) below, one curve per real link (a task skill that names an area skill). Click a skill to
see its details and text; its own links light up."""

import from models { SkillsView, SkillNode }
import from api { get_skills }
import from .parts { Markdown, fmtInt }

def:pub SkillsPage(tick: int, initSel: str = "", initVer: str = "") -> JsxElement {
    has v: SkillsView = SkillsView(),
        loaded: bool = False,
        sel: str = "",
        ver: str = "",
        showText: bool = False;

    can with [initSel, initVer] entry {
        if initSel {
            sel = initSel;
            ver = initVer;
            showText = True;
        }
    }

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
    pkg = [x for x in v.tasks + v.areas if x.status != "candidate"];
    cands = [x for x in v.areas if x.status == "candidate"];
    words = sum([x.words for x in pkg]);
    drafts = [d.split("\u001f") for d in cur.drafts] if cur is not None else [];
    shownDraft = [d for d in drafts if d[0] == ver];
    shownText = shownDraft[0][2] if len(shownDraft) > 0 else (cur.text if cur is not None else "");
    shownVer = shownDraft[0][0] if len(shownDraft) > 0 else (cur.version if cur is not None else "");
    shownWords = shownDraft[0][1] if len(shownDraft) > 0 else (str(cur.words) if cur is not None else "");
    shownPath = (cur.path.replace("/" + cur.version + "/", "/" + shownVer + "/") if len(shownDraft) > 0 else cur.path) if cur is not None else "";

    def pick(id: str, v2: str) {
        sel = id;
        ver = v2;
        showText = v2 != "";
        window.history.replaceState(None, "", "#/skills/" + id + (("/" + v2) if v2 else ""));
    }

    <div>
        <div className="topbar">
            <div className="topbar-title"><h1>Skill package</h1><div className="topbar-sub">{"In the package: " + str(len(pkg)) + " skills, " + fmtInt(words) + " words" + ((" · waiting for approval: " + ", ".join([c.id for c in cands])) if len(cands) > 0 else "")}</div></div>
        </div>
        {(<p className="page muted">Loading...</p>) if not loaded else None}
        {(<div className="hier">
            <div className="label hier-label">Task skills</div>
            <div className="hier-row" style={{"gridTemplateColumns": "repeat(" + str(nT) + ", minmax(0, 1fr))"}}>
                {[<div key={t.id} className="hier-cell">
                    <button className={"snode" + (" sel" if t.id == sel else "")} onClick={lambda { pick(t.id, ""); }}>
                        <span className="snode-name">{t.id}</span>
                        <span className="snode-meta">{t.version + "  " + str(t.words) + " words"}</span>
                    </button>
                  </div> for t in v.tasks]}
            </div>
            <div className="hier-mid"><span className="label hier-mid-label">Area skills</span>
            <svg viewBox="0 0 100 100" preserveAspectRatio="none" aria-hidden="true">
                {[<path key={l} d={"M " + str(tx.get(l.split(">")[0], 0)) + " 0 C " + str(tx.get(l.split(">")[0], 0)) + " 55, " + str(ax.get(l.split(">")[1], 0)) + " 45, " + str(ax.get(l.split(">")[1], 0)) + " 100"}
                        fill="none" stroke={"#B4BAC4" if sel in l.split(">") else "#262B33"} strokeWidth="1.3" vectorEffect="non-scaling-stroke"></path> for l in v.links]}
            </svg></div>
            <div className="hier-row" style={{"gridTemplateColumns": "repeat(" + str(nA) + ", minmax(0, 1fr))"}}>
                {[<div key={a.id} className="hier-cell">
                    <button className={"snode" + (" sel" if a.id == sel else "") + (" linked" if a.id in linked or sel in linked and a.id == sel else "") + (" cand" if a.status == "candidate" else "")} onClick={lambda { pick(a.id, ""); }}>
                        <span className="snode-name">{a.id}{(<span className="pill pill-candidate">candidate</span>) if a.status == "candidate" else None}</span>
                        <span className="snode-meta">{a.version + "  " + str(a.words) + " words"}</span>
                    </button>
                  </div> for a in v.areas]}
            </div>
          </div>) if loaded else None}

        {(<div className="skill-detail">
            <div style={{"flex": "1 1 320px"}}>
                <div style={{"display": "flex", "alignItems": "center", "gap": "8px"}}>
                    <h2 style={{"margin": "0", "fontSize": "16px"}}>{cur.id}</h2>
                    <span className="mono muted">{shownVer}</span>
                    <span className={"pill " + ("pill-candidate" if cur.status == "candidate" and shownVer == cur.version else ("pill" if cur.status == "candidate" else "pill-done"))}>{("candidate, not approved yet" if shownVer == cur.version else "older draft, not proposed") if cur.status == "candidate" else "in the package"}</span>
                </div>
                <dl className="stats">
                    <div className="stat"><dt>Words</dt><dd>{shownWords}</dd></div>
                    <div className="stat"><dt>Layer</dt><dd>{cur.layer}</dd></div>
                </dl>
                <div className="label" style={{"marginTop": "14px"}}>{"Points to" if cur.layer == "task" else "Used by"}</div>
                <div style={{"display": "flex", "flexWrap": "wrap", "gap": "6px", "marginTop": "6px"}}>
                    {[<button key={x} className="chip chipbtn" onClick={lambda { pick(x, ""); }}>{x}</button> for x in linked if x != sel]}
                    {(<span className="small muted">{"No task skill points to it yet." if cur.layer == "area" else "It names no area skill."}</span>) if len(linked) <= 1 else None}
                </div>
                {(<div><div className="label" style={{"marginTop": "14px"}}>Drafts</div>
                    <div className="seg" style={{"display": "inline-flex", "marginTop": "6px"}}>
                        {[<button key={d[0]} className={"on" if (d[0] == ver or (not ver and d[0] == cur.version)) else ""} onClick={lambda { pick(sel, d[0]); }}>{d[0] + " · " + d[1] + " words"}</button> for d in drafts]}
                    </div>
                    <p className="small muted">{(<a href="#/decisions">Approve or reject it under Decisions</a>) if shownVer == cur.version else (<span>{"This older draft is kept for comparison; " + cur.version + " is the one proposed."}</span>)}</p></div>) if cur.status == "candidate" and len(drafts) > 0 else None}
                <div className="label" style={{"marginTop": "14px"}}>Path</div>
                <div className="mono small" style={{"marginTop": "4px", "color": "var(--ink2)", "wordBreak": "break-all"}}>{shownPath}</div>
                <div className="actions"><button onClick={lambda { showText = not showText; }}>{"Hide the skill" if showText else "Read the skill"}</button></div>
            </div>
            <div style={{"flex": "2 1 460px"}}>
                {(<div className="card skilltext"><Markdown text={shownText}/></div>) if showText else None}
            </div>
          </div>) if cur is not None else None}
    </div>
}
