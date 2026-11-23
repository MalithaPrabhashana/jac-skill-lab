"""One student run: the task prompt, every step the agent took, and the project it wrote."""

import from models { RunDetail, Step }
import from api { get_run, get_run_file }
import from .parts { StatusPill, Doc, Markdown, money }

def:pub RunView(exp: str, batch: str, name: str, tick: int) -> JsxElement {
    has data: RunDetail = RunDetail(),
        openFile: str = "",
        fileText: str = "",
        loaded: bool = False;

    async can with [exp, batch, name, tick] entry {
        data = await get_run(exp, batch, name, tick);
        loaded = True;
    }

    async def showFile(path: str) -> None {
        openFile = path;
        fileText = await get_run_file(exp, batch, name, path);
        setTimeout(lambda { el: any = document.querySelector(".fileview"); if el { el.scrollIntoView({"block": "start", "behavior": "smooth"}); } }, 50);
    }

    r = data.row;

    <div>
        <h2>{(("Student " if "forge" in exp else "Run ") + str(r.run)) + " · " + r.task.replace("forge-", "")}</h2>
        <p className="small muted" style={{"marginTop": "-6px"}}>{"Skills given to the student: " + r.arm}</p>
        {(<p className="muted">Loading...</p>) if not loaded else None}
        <div className="facts">
            {(<StatusPill status={r.status}/>) if r.tests_total == 0 else None}
            <span>{(str(r.tests_passed) + " of " + str(r.tests_total) + " checks passed") if r.tests_total > 0 else ""}</span>
            <span>{str(r.turns) + " turns"}</span>
            <span>{money(r.cost) if r.cost > 0 else ""}</span>
            <span>{((str(int(r.duration / 60 + 0.5)) + " min") if r.duration >= 90 else (str(r.duration) + " s")) if r.duration > 0 else ""}</span>
            <span className="muted">{"sandbox: " + r.sandbox if r.sandbox else ""}</span>
        </div>
        {(<p className="small">{"Skills loaded: " + ", ".join(r.skills)}</p>) if len(r.skills) > 0 else None}
        {(<div className="failed"><strong>{"Failed checks (" + str(len(r.failed)) + ")"}</strong>{[<p key={f} className="small">{f}</p> for f in r.failed]}</div>) if len(r.failed) > 0 else None}
        <details className="doc"><summary>What the user asked for</summary><p className="askbox">{data.prompt.replace("\n", " ")}</p></details>
        <div className="split">
            <div className="steps">
                <h3>{"Steps · " + str(len([s for s in data.steps if s.n > 0])) + " tool calls"}</h3>
                <p className="small muted" style={{"margin": "0 0 8px"}}>A turn is one model reply; it can make several tool calls, or none.</p>
                {[
                    <div key={str(i)} className={"step step-" + s.kind + (" step-bad" if not s.ok else "") + (" step-denied" if s.denied else "")}>
                        <span className="step-n">{str(s.n) if s.n > 0 else ""}</span>
                        {(<span className="step-text md-say"><Markdown text={s.text}/></span>) if s.kind == "say" and len(s.text) > 160 else (<span className="step-text" title={s.text}>{s.text}</span>)}
                        {(<span className="step-out">{s.outcome}</span>) if s.outcome else None}
                        {(<span className="pill pill-fail">denied</span>) if s.denied else None}
                    </div>
                    for (i, s) in enumerate(data.steps)
                ]}
            </div>
            <div className="files">
                <h3>Project files</h3>
                {[
                    <button key={f} className={"file" + (" active" if f == openFile else "")} onClick={lambda { showFile(f); }}>{f}</button>
                    for f in data.files
                ]}
                {(<div className="fileview"><div className="fileview-head mono">{openFile}</div><pre className="code">{fileText}</pre></div>) if openFile else None}
            </div>
        </div>
    </div>
}
