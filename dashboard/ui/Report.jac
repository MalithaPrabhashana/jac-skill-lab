"""A package test's result page: the headline, each setup's score, whether the gaps are real,
what we learned, and every check and app. Reads PkgReport (report.json + FINDINGS.md)."""

import from models { PkgReport, PkgSetup, PkgDiff, PkgCheck, PkgApp, PkgSection }
import from .parts { Markdown, money, startsNum }

"""0.5833 as "58%"."""
def:pub pct(x: float) -> str {
    return str(int(x * 100 + 0.5)) + "%";
}

def:pub ratio(a: int, b: int) -> float {
    return a / b if b > 0 else 0.0;
}

"""Setup colors by position; every bar also carries the setup's letter and value."""
def:pub setupClass(i: int) -> str {
    return "sx sx" + str(i % 4);
}

"""What a setup is, in words: the skills it adds or drops against the first, and how they load."""
def:pub describe(s: PkgSetup, i: int, all: list[PkgSetup]) -> str {
    what = "";
    twin = "";
    for (j, o) in enumerate(all) {
        if j < i and twin == "" and o.preload != s.preload and len(o.skills) == len(s.skills) and len([k for k in s.skills if k not in o.skills]) == 0 {
            twin = o.name;
        }
    }
    if twin {
        what = "The same " + str(len(s.skills)) + " skills as " + twin;
    } elif i == 0 or (len(s.added) == 0 and len(s.removed) == 0) {
        what = "The " + str(len(s.skills)) + " skills in the package";
    } else {
        bits: list[str] = [];
        if len(s.added) > 0 {
            bits.append("adds " + ", ".join(s.added));
        }
        if len(s.removed) > 0 {
            bits.append("drops " + ", ".join(s.removed));
        }
        what = "Same as the first setup, " + " and ".join(bits);
    }
    return what + (". All skill text loaded before the student starts." if s.preload else ". The student opens a skill when it decides to.");
}

"""claude-haiku-4-5-20251001 as "Haiku 4.5"."""
def:pub modelName(m: str) -> str {
    parts = m.replace("claude-", "").split("-");
    if len(parts) >= 3 and startsNum(parts[1]) {
        return parts[0][:1].upper() + parts[0][1:] + " " + parts[1] + "." + parts[2][:1];
    }
    return m;
}

"""A p-value as words a reader can act on."""
def:pub chanceWords(p: float) -> str {
    if p < 0.05 {
        return "unlikely to be chance";
    } elif p < 0.2 {
        return "might be chance; needs more apps";
    }
    return "could easily be chance";
}

def:pub chanceClass(p: float) -> str {
    return "pill pill-done" if p < 0.05 else ("pill pill-open" if p < 0.2 else "pill");
}

def:pub best(r: PkgReport) -> str {
    name = "";
    top = -1.0;
    for s in r.setups {
        if s.mean > top {
            top = s.mean;
            name = s.name;
        }
    }
    return name;
}

"""One square per app: filled when it passed. Shows n of m in text too."""
def:pub Squares(n: int, of: int, cls: str) -> JsxElement {
    <span className="squares" title={str(n) + " of " + str(of) + " apps"}>
        {[<span key={str(i)} className={"sq" + ((" on " + cls) if i < n else "")}></span> for i in range(of)]}
        <span className="sq-num">{str(n) + "/" + str(of)}</span>
    </span>
}

def:pub SetupBars(r: PkgReport) -> JsxElement {
    win = best(r);
    <div className="pk-setups">
        {[<div key={s.name} className="pk-setup">
            <div className="pk-setup-head">
                <span className={"pk-letter " + setupClass(i)}>{s.name}</span>
                <span className="pk-desc">{describe(s, i, r.setups)}</span>
                {(<span className="pill pill-done">best</span>) if s.name == win else None}
            </div>
            <div className="pk-bar-row" title={s.name + ": " + pct(s.mean) + " of checks passed on average, over " + str(s.runs) + " apps"}>
                <span className="pk-track"><span className={"pk-bar " + setupClass(i)} style={{"width": pct(s.mean)}}></span></span>
                <span className="pk-val">{pct(s.mean)}</span>
            </div>
            <div className="pk-sub small muted">
                {"checks passed on average · " + str(s.full) + " of " + str(s.runs) + " apps fully working · " + str(s.served) + " of " + str(s.runs) + " started · " + money(s.cost) + " per app"}
            </div>
            <details className="pk-skills"><summary className="small">{str(len(s.skills)) + " skills"}</summary>
                <ul className="small">{[<li key={k}>{k}{(<span className="pill pill-new" style={{"marginLeft": "6px"}}>added</span>) if k in s.added else None}</li> for k in s.skills]}</ul>
            </details>
          </div> for (i, s) in enumerate(r.setups)]}
    </div>
}

def:pub Diffs(r: PkgReport) -> JsxElement {
    <div className="pk-diffs">
        {[<div key={d.a + d.b} className="pk-diff">
            <span className="pk-diff-pair">{d.a + " vs " + d.b}</span>
            <span className={"pk-diff-pts " + ("up" if d.points > 0 else ("down" if d.points < 0 else ""))}>{("+" if d.points > 0 else "") + str(d.points) + " points"}</span>
            <span className={chanceClass(d.p)}>{chanceWords(d.p)}</span>
            <span className="small muted mono">{"p = " + str(d.p)}</span>
          </div> for d in r.diffs]}
        <p className="small muted">A permutation test on the checks each app passed. Below 0.05 means a gap this big rarely comes from luck; with 8 apps a setup, gaps under about 20 points usually do not reach it.</p>
    </div>
}

def:pub CheckTable(r: PkgReport, rows: list[PkgCheck], grouped: bool) -> JsxElement {
    <div className="tablebox"><table className="pk-checks">
        <thead><tr>
            {(<th>#</th>) if not grouped else None}
            <th>{"Kind of check" if grouped else "What the judge checked"}</th>
            {[<th key={s.name}><span className={"pk-letter " + setupClass(i)}>{s.name}</span></th> for (i, s) in enumerate(r.setups)]}
        </tr></thead>
        <tbody>
            {[<tr key={str(c.id) + c.text}>
                {(<td className="mono muted">{c.id}</td>) if not grouped else None}
                <td className="q">{c.text}{(<span className="small muted">{"  (checks " + ", ".join([str(x) for x in c.ids]) + ")"}</span>) if grouped else None}</td>
                {[<td key={s.name}>{(<Squares n={c.passed[i] if i < len(c.passed) else 0} of={c.possible[i] if i < len(c.possible) else 0} cls={setupClass(i)}/>) if not grouped else
                    (<span className="pk-cell"><span className="pk-track small-track"><span className={"pk-bar " + setupClass(i)} style={{"width": pct(ratio(c.passed[i], c.possible[i]))}}></span></span><span className="mono small">{str(c.passed[i]) + " of " + str(c.possible[i])}</span></span>)}</td>
                  for (i, s) in enumerate(r.setups)]}
              </tr> for c in rows]}
        </tbody>
    </table></div>
}

"""Every app as a row of check dots; a dot's tooltip is the judge's evidence."""
def:pub AppGrid(exp: str, r: PkgReport) -> JsxElement {
    n = len(r.checks);
    <div className="tablebox"><table className="pk-apps">
        <thead><tr>
            <th>App</th><th>Score</th>
            {[<th key={str(c.id)} className="mono" title={c.text}>{c.id}</th> for c in r.checks]}
            <th>Skills it opened</th><th>Cost</th>
        </tr></thead>
        {[<tbody key={s.name} className="pk-group">
            {[<tr key={s.name + str(a.run)}>
                <td><a href={"#/run/" + exp + "/" + s.name + "/" + a.dir}><span className={"pk-letter " + setupClass(i)}>{s.name}</span>{" app " + str(a.run)}</a></td>
                <td className="mono">{(str(a.passed) + "/" + str(n)) if a.served else (<span className="pill pill-fail">did not start</span>)}</td>
                {[<td key={str(k)} className="pk-dotcell"><span className={"pk-dot " + (("pass" if a.items[k] else "fail") if a.served and k < len(a.items) else "none")}
                    title={"Check " + str(k + 1) + ": " + ((("passed. " if a.items[k] else "failed. ") + (a.evidence[k] if k < len(a.evidence) else "")) if a.served and k < len(a.items) else "app did not start")}></span></td>
                  for k in range(n)]}
                <td className="small">{", ".join([o.replace("jac-", "") for o in a.opened]) if len(a.opened) > 0 else ("all, preloaded" if s.preload else "none")}</td>
                <td className="mono small">{money(a.cost)}</td>
              </tr> for a in s.apps]}
          </tbody> for (i, s) in enumerate(r.setups)]}
    </table></div>
}

def:pub PackageReport(exp: str, r: PkgReport) -> JsxElement {
    <div className="pk">
        <section className="card pk-hero">
            <div className="label">Result</div>
            <p className="pk-headline">{r.headline if r.headline else "Package test: " + " vs ".join([s.name for s in r.setups])}</p>
            {(<p className="muted">{r.lead}</p>) if r.lead else None}
            <div className="pk-meta small">
                <span>{"Exam: "}<a href={"#/area/" + r.task_area + "/" + r.task_name}>{r.task_name}</a></span>
                <span>{str(len(r.setups[0].apps) if len(r.setups) > 0 else 0) + " apps per setup"}</span>
                <span>{"Students: " + (", ".join([modelName(m) for m in r.models]) if len(r.models) > 0 else "unknown")}</span>
                <span>{"Spend " + money(r.total_cost) + " (students and judges)"}</span>
            </div>
        </section>

        <h3>Score per setup</h3>
        <p className="small muted">Each setup built the same app with a different set of skills. The bar is the share of the exam's checks an app passed, averaged over its apps.</p>
        <SetupBars r={r}/>

        {(<div><h3>Are the gaps real?</h3><Diffs r={r}/></div>) if len(r.diffs) > 0 else None}

        {(<div>
            <h3>What we learned</h3>
            <div className="pk-findings">
                {[<div key={f.title} className="card pk-finding"><div className="pk-num">{str(i + 1)}</div><div><strong>{f.title}</strong><Markdown text={f.body}/></div></div>
                  for (i, f) in enumerate(r.findings)]}
            </div>
          </div>) if len(r.findings) > 0 else None}

        {(<div><h3>By kind of check</h3><CheckTable r={r} rows={r.groups} grouped={True}/></div>) if len(r.groups) > 0 else None}

        <h3>Every check</h3>
        <p className="small muted">One square per app; filled squares passed that check.</p>
        <CheckTable r={r} rows={r.checks} grouped={False}/>

        <h3>Every app</h3>
        <p className="small muted">Green passed, red failed, grey: the app never started. Hover a dot for what the judge saw; open an app for its full build log.</p>
        <AppGrid exp={exp} r={r}/>

        {[<div key={n.title}><h3>{n.title}</h3><div className="card"><Markdown text={n.body}/></div></div> for n in r.notes]}
    </div>
}
