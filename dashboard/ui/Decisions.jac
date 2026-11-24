"""Decisions: what the forge asks a person, as an inbox. Open ones first; answers are written back
to the decision file (approved, rejected, more-runs) with an optional note."""

import from models { ForgeDecision }
import from api { list_decisions, decide }

def:pub DecisionsPage(tick: int, onChanged: any, initSel: str = "") -> JsxElement {
    has items: list[ForgeDecision] = [],
        loaded: bool = False,
        sel: str = "",
        note: str = "",
        msg: str = "",
        showSettled: bool = False;

    can with [sel] entry {
        try {
            saved = localStorage.getItem("sf-note-" + sel);
            note = saved if saved else "";
        } except Exception {
            note = "";
        }
    }

    async can with [tick] entry {
        items = await list_decisions(tick);
        loaded = True;
        if not sel and initSel {
            sel = initSel.replace("~", "/");
        }
        if not sel and len(items) > 0 {
            sel = items[0].exp + "/" + items[0].id;
        }
    }

    async def answer(status: str) {
        parts = sel.split("/");
        msg = await decide(parts[0], parts[1], status, note);
        try { localStorage.removeItem("sf-note-" + sel); } except Exception { }
        note = "";
        items = await list_decisions(int(Date.now()));
        onChanged();
    }

    cur = None;
    for d in items {
        if d.exp + "/" + d.id == sel {
            cur = d;
        }
    }
    nOpen = len([d for d in items if d.status == "open"]);
    latestExp = max([d.exp for d in items]) if len(items) > 0 else "";
    runBase = ("#/forge/" if cur is None or cur.exp == latestExp else "#/forge/" + cur.exp + "/");
    shown = [d for d in items if d.status == "open"];
    settled = [d for d in items if d.status != "open" and (showSettled or d.exp + "/" + d.id == sel)];
    nSettled = len(items) - nOpen;

    <div className="inbox">
        <section className="inbox-list" aria-label="Decisions">
            <div className="topbar"><div className="topbar-title"><h1>Decisions</h1><div className="topbar-sub">{(str(nOpen) + " waiting for you") if nOpen > 0 else "Nothing is waiting for you"}</div></div></div>
            {(<p className="page muted">Loading...</p>) if not loaded else None}
            {(<p className="page muted">Nothing yet. The forge asks here when it needs a person.</p>) if loaded and len(items) == 0 else None}
            {[<button key={d.exp + d.id} className={"inbox-item" + (" sel" if d.exp + "/" + d.id == sel else "")} onClick={lambda { sel = d.exp + "/" + d.id; msg = ""; window.history.replaceState(None, "", "#/decisions/" + d.exp + "~" + d.id); }}>
                <span style={{"display": "flex", "justifyContent": "space-between", "gap": "8px"}}>
                    <span className={"inbox-kind" + (" k-done" if d.status in ["approved", "info", "resolved"] else (" k-muted" if d.status not in ["open"] else ""))}>{d.kind}</span>
                    <span className="small" style={{"color": "var(--faint)"}}>{d.t[11:]}</span>
                </span>
                <span style={{"display": "block", "marginTop": "4px", "fontWeight": "500"}}>{d.title[:1].upper() + d.title[1:]}</span>
                <span className="small muted" style={{"display": "block", "marginTop": "2px"}}>{d.exp + " · " + d.status}</span>
              </button> for d in shown]}
            {(<button className="linkbtn inbox-toggle" onClick={lambda { if len(settled) > 0 { showSettled = False; sel = items[0].exp + "/" + items[0].id; } else { showSettled = True; } }}>{"Hide settled" if len(settled) > 0 else ("Show " + str(nSettled) + " settled")}</button>) if nSettled > 0 else None}
            {[<button key={d.exp + d.id} className={"inbox-item" + (" sel" if d.exp + "/" + d.id == sel else "")} onClick={lambda { sel = d.exp + "/" + d.id; msg = ""; window.history.replaceState(None, "", "#/decisions/" + d.exp + "~" + d.id); }}>
                <span style={{"display": "flex", "justifyContent": "space-between", "gap": "8px"}}>
                    <span className={"inbox-kind" + (" k-done" if d.status in ["approved", "info", "resolved"] else (" k-muted" if d.status not in ["open"] else ""))}>{d.kind}</span>
                    <span className="small" style={{"color": "var(--faint)"}}>{d.t[11:]}</span>
                </span>
                <span style={{"display": "block", "marginTop": "4px", "fontWeight": "500"}}>{d.title[:1].upper() + d.title[1:]}</span>
                <span className="small muted" style={{"display": "block", "marginTop": "2px"}}>{d.exp + " · " + d.status}</span>
              </button> for d in settled]}

        </section>

        <section className="inbox-detail" aria-label="Decision">
            {(<div>
                <div className="topbar">
                    <div className="topbar-title"><h1>{cur.title[:1].upper() + cur.title[1:]}</h1><div className="topbar-sub">{cur.exp + " · " + cur.t}</div></div>
                    <span className={"pill pill-" + cur.status}>{cur.status}</span>
                </div>
                <div className="page" style={{"maxWidth": "900px"}}>
                    {(<div className={"verdict " + ("v-good" if cur.recommend == "approve" else "v-bad")}>
                        <div className="label">{"Recommended: " + cur.recommend}</div>
                        <p>{cur.verdict}</p>
                      </div>) if cur.verdict else None}
                    {(<div className={"notice" + (" good" if cur.status == "approved" else " quiet")}><span>{"You answered: " + cur.status + ((". " + cur.note) if cur.note else ".")}</span></div>) if cur.status in ["approved", "rejected", "more-runs"] else None}
                    {(<p className="small muted">{"Resolved by a person during the run; nothing to answer." if cur.status == "resolved" else "Settled automatically; nothing to answer."}</p>) if cur.status not in ["open", "approved", "rejected", "more-runs"] else None}
                    {(<div className="notice quiet"><span>{cur.note}</span></div>) if cur.status == "resolved" and cur.note else None}
                    <div className="label" style={{"margin": "16px 0 6px"}}>What happened</div>
                    <div className="whatbox">{[<p key={str(i)}>{ln}</p> for (i, ln) in enumerate(cur.data_text.split("\n"))]}</div>
                    <div className="evidence">
                        {(<a href={cur.skill_link}>Read the skill</a>) if cur.skill_link else None}
                        {(<a href={runBase + "step-final"}>Final exam results</a>) if cur.kind == "skill" else None}
                        {(<a href={runBase + "step-tests/open-" + cur.data_text.split("\n")[0].replace("Area: ", "") + "~test~gate"}>See every try for this test</a>) if cur.kind == "tests" else None}
                        <a href={runBase + "step-report"}>Run report</a>
                    </div>
                    {(<div className="answerbox">
                        <label className="small muted" style={{"display": "block"}}>Note (optional)
                            <input type="text" value={note} placeholder="Why you decided this" onChange={lambda (e: ChangeEvent) { note = e.target.value; try { localStorage.setItem("sf-note-" + sel, e.target.value); } except Exception { } }} style={{"display": "block", "width": "100%", "marginTop": "5px"}}/>
                        </label>
                        <div className="actions">
                            {(<button className="primary" onClick={lambda { answer("rejected"); }}>Reject</button>) if cur.recommend == "reject" else None}
                            <button className={"primary" if cur.recommend != "reject" else ""} onClick={lambda { answer("approved"); }}>Approve</button>
                            <button onClick={lambda { answer("more-runs"); }}>Run more first</button>
                            {(<button className="danger" onClick={lambda { answer("rejected"); }}>Reject</button>) if cur.recommend != "reject" else None}
                        </div>
                        <p className="small muted" style={{"marginTop": "8px"}}>Your answer is written to the decision file. "Run more first" asks for more evidence; it starts no runs from here.</p>
                      </div>) if cur.status == "open" else None}
                    {(<p className="small muted">{msg}</p>) if msg else None}
                </div>
              </div>) if cur is not None else (<p className="page muted">Select a decision.</p>)}
        </section>
    </div>
}
