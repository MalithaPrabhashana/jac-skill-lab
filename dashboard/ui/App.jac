"""Dashboard shell: a sidebar, navigation kept in the URL hash, and a poll that refreshes every view.

Routes: #/ and #/forge[/<exp>][/step-<name>] (the live run), #/decisions, #/skills, #/experiments, #/exp/<exp>,
#/run/<exp>/<batch>/<run>, #/areas, #/area/<area>.
"""

import from "react" { useEffect }
import from api { list_decisions, forge_status }
import from models { ForgeDecision }
import from .Experiments { ExperimentList, ExperimentView }
import from .Run { RunView }
import from .Areas { AreaList, AreaView }
import from .Forge { ForgePage }
import from .Home { HomePage }
import from .Decisions { DecisionsPage }
import from .Skills { SkillsPage }
import from .parts { STEP_NAMES }

def:pub DashboardApp -> JsxElement {
    has route: list[str] = [],
        tick: int = 0,
        live: bool = True,
        openCount: int = 0,
        updated: int = 0,
        now: int = 0,
        flash: bool = False,
        runState: str = "",
        latestName: str = "";

    def readHash {
        h = window.location.hash.replace("#/", "").replace("#", "");
        route = [decodeURIComponent(p) for p in h.split("/") if p];
    }

    def go(path: str) {
        window.location.hash = "#/" + path;
    }

    def refresh {
        tick = int(Date.now());
        flash = True;
        setTimeout(lambda { flash = False; }, 900);
    }

    can with entry {
        readHash();
        if not document.querySelector("link[rel=icon]") {
            icon: any = document.createElement("link");
            icon.setAttribute("rel", "icon");
            icon.setAttribute("href", "data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 16 16'%3E%3Crect width='16' height='16' rx='3' fill='%235B9DFF'/%3E%3Cpath d='M4 8.5l2.5 2.5L12 5' stroke='%230F1114' stroke-width='2' fill='none'/%3E%3C/svg%3E");
            head: any = document.head;
            head.appendChild(icon);
        }
    }

    async can with [tick] entry {
        ds = await list_decisions(tick);
        openCount = len([d for d in ds if d.status == "open"]);
        fs = await forge_status(tick);
        runState = fs.split("|")[0];
        latestName = fs.split("|")[1] if "|" in fs else "";
        updated = int(Date.now());
    }

    useEffect(lambda {
        onHash = lambda { readHash(); };
        window.addEventListener("hashchange", onHash);
        window.addEventListener("popstate", onHash);
        return lambda { window.removeEventListener("hashchange", onHash); window.removeEventListener("popstate", onHash); };
    }, []);

    useEffect(lambda {
        interval = setInterval(lambda { if live { tick = int(Date.now()); } }, 8000);
        return lambda { clearInterval(interval); };
    }, [live]);

    useEffect(lambda {
        clock = setInterval(lambda { now = int(Date.now()); }, 1000);
        return lambda { clearInterval(clock); };
    }, []);

    page = route[0] if len(route) > 0 else "home";
    known = ["home", "forge", "decisions", "skills", "experiments", "exp", "run", "areas", "area"];
    useEffect(lambda {
        act: any = document.querySelector(".side .nav.active");
        if act { act.scrollIntoView({"inline": "center", "block": "nearest"}); }
    }, [route]);
    titles = {"home": "Overview", "forge": "Latest run", "decisions": "Decisions", "skills": "Skills", "experiments": "Past experiments",
              "exp": "Experiment", "run": "Run log", "areas": "Test library", "area": "Area"};
    document.title = titles.get(page, "Not found") + " · Skill Forge";
    ago = int((now - updated) / 1000) if updated > 0 and now > 0 else 0;
    runStep = "probe" if len(route) > 2 and route[2].startswith("probe-") else ("tune" if len(route) > 2 and route[2].startswith("tune-") else ("final" if len(route) > 2 and route[2].startswith("final-") else "probe"));
    runFrom = "forge" if page == "run" and len(route) > 4 and route[4] == "live" else "exp";
    stepParts = [p for p in route[1:] if p.startswith("step-")];
    forgeStep = stepParts[0].replace("step-", "") if len(stepParts) > 0 else "";
    openParts = [p for p in route[1:] if p.startswith("open-")];
    forgeOpen = openParts[0].replace("open-", "").replace("~", "|") if len(openParts) > 0 else "";
    areaParts = [p for p in route[1:] if p.startswith("area-")];
    forgeArea = areaParts[0].replace("area-", "") if len(areaParts) > 0 else "";
    forgeExpRaw = route[1] if len(route) > 1 and not route[1].startswith("step-") and not route[1].startswith("open-") else "";
    forgeExp = "" if forgeExpRaw == latestName else forgeExpRaw;

    <div className="shell">
        <nav className="side" aria-label="Sections">
            <div className="brand">Skill Forge</div>
            <a href="#/" className={"nav" + (" active" if page == "home" else "")}>Overview</a>
            <a href="#/forge" className={"nav" + (" active" if (page == "forge" and not forgeExp) or (page == "run" and runFrom == "forge") else "")}>Latest run{(<span className={"count-live" + ("" if runState == "running" else " off")}>{runState}</span>) if runState and runState != "none" else None}</a>
            <a href="#/decisions" className={"nav" + (" active" if page == "decisions" else "")}>
                Decisions{(<span className="badge">{openCount}</span>) if openCount > 0 else None}
            </a>
            <a href="#/skills" className={"nav" + (" active" if page == "skills" else "")}>Skills</a>
            <div className="nav-sep"></div>
            <div className="label" style={{"padding": "0 10px 4px"}}>Lab notebook</div>
            <a href="#/experiments" className={"nav" + (" active" if page == "experiments" or page == "exp" or (page == "forge" and forgeExp) or (page == "run" and runFrom == "exp") else "")}>Past experiments</a>
            <a href="#/areas" className={"nav" + (" active" if page == "areas" or page == "area" else "")}>Test library</a>
            <div className="side-foot">
                <label title="Reload the numbers on every page every 8 seconds"><input type="checkbox" checked={live} onChange={lambda (e: ChangeEvent) { live = e.target.checked; }}/>{" auto-refresh every 8 s" + ("" if live else " (off)")}</label>
                <button className={"primary-quiet" + (" flash" if flash else "")} onClick={refresh}>{"Updated " + (str(ago) + " s ago" if ago < 60 else str(int(ago / 60)) + " min ago") + " · refresh"}</button>
            </div>
        </nav>
        <div className="content">
            {(<HomePage tick={tick} onGo={lambda (p: str) { go(p); }}/>) if page == "home" else None}
            {(<div className="page notfound"><h1>Page not found</h1><p className="muted">This address does not exist.</p><p><a href="#/">Go to the Overview</a> or <a href="#/forge">the live run</a>.</p></div>) if page not in known else None}
            {(<nav className="crumbs page-crumbs" aria-label="Breadcrumb"><a href="#/experiments">Past experiments</a><span>/</span><span>{forgeExpRaw}</span></nav>) if page == "forge" and forgeExpRaw else None}
            {(<ForgePage exp={forgeExp} initStep={forgeStep} initOpen={forgeOpen} initArea={forgeArea} tick={tick}
                onRun={lambda (e: str, batch: str, name: str) { go("run/" + e + "/" + batch + "/" + name + "/live"); }}
                onPick={lambda (name: str) { go("forge/" + name); }}/>) if page == "forge" else None}
            {(<DecisionsPage tick={tick} onChanged={refresh} initSel={route[1] if len(route) > 1 else ""}/>) if page == "decisions" else None}
            {(<SkillsPage tick={tick} initSel={route[1] if len(route) > 1 else ""} initVer={route[2] if len(route) > 2 else ""}/>) if page == "skills" else None}
            {(<div className="page"><ExperimentList tick={tick} onOpen={lambda (name: str) { go("exp/" + name); }}/></div>) if page == "experiments" else None}
            {(<div className="page"><nav className="crumbs" aria-label="Breadcrumb"><a href="#/experiments">Past experiments</a><span>/</span><span>{route[1]}</span></nav><ExperimentView exp={route[1]} tick={tick}
                onRun={lambda (batch: str, name: str) { go("run/" + route[1] + "/" + batch + "/" + name); }}
                onChanged={refresh}/></div>) if page == "exp" and len(route) > 1 else None}
            {(<div className="page">
                {(<nav className="crumbs" aria-label="Breadcrumb"><a href={"#/forge/" + ("" if route[1] == latestName else route[1] + "/") + "step-" + runStep}>{"Run " + route[1] + " · " + STEP_NAMES.get(runStep, runStep)}</a><span>/</span><span>{"Student " + route[3].split("__r")[-1] + " · " + route[3].split("__")[0].replace("forge-", "")}</span></nav>) if runFrom == "forge" else (<nav className="crumbs" aria-label="Breadcrumb"><a href="#/experiments">Past experiments</a><span>/</span><a href={"#/exp/" + route[1]}>{route[1]}</a><span>/</span><span>{route[3].split("__")[0] + ", run " + route[3].split("__r")[-1]}</span></nav>)}
                <RunView exp={route[1]} batch={route[2]} name={route[3]} tick={tick}/>
              </div>) if page == "run" and len(route) > 3 else None}
            {(<div className="page"><AreaList tick={tick} onOpen={lambda (name: str) { go("area/" + name); }}/></div>) if page == "areas" else None}
            {(<div className="page"><nav className="crumbs" aria-label="Breadcrumb"><a href="#/areas">Test library</a><span>/</span><span>{route[1].replace("forge-", "")}</span></nav><AreaView area={route[1]} tick={tick} initTask={route[2] if len(route) > 2 else ""}/></div>) if page == "area" and len(route) > 1 else None}
        </div>
    </div>
}
