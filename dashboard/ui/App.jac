"""Dashboard shell: a sidebar, navigation kept in the URL hash, and a poll that refreshes every view.

Routes: #/ and #/forge[/<exp>] (the live run), #/decisions, #/skills, #/experiments, #/exp/<exp>,
#/run/<exp>/<batch>/<run>, #/areas, #/area/<area>.
"""

import from "react" { useEffect }
import from api { list_decisions }
import from models { ForgeDecision }
import from .Experiments { ExperimentList, ExperimentView }
import from .Run { RunView }
import from .Areas { AreaList, AreaView }
import from .Forge { ForgePage }
import from .Home { HomePage }
import from .Decisions { DecisionsPage }
import from .Skills { SkillsPage }

def:pub DashboardApp -> JsxElement {
    has route: list[str] = [],
        tick: int = 0,
        live: bool = True,
        openCount: int = 0;

    def readHash {
        h = window.location.hash.replace("#/", "").replace("#", "");
        route = [p for p in h.split("/") if p];
    }

    def go(path: str) {
        window.location.hash = "#/" + path;
    }

    def refresh {
        tick = int(Date.now());
    }

    can with entry {
        readHash();
        document.title = "Skill Forge";
    }

    async can with [tick] entry {
        ds = await list_decisions(tick);
        openCount = len([d for d in ds if d.status == "open"]);
    }

    useEffect(lambda {
        onHash = lambda { readHash(); };
        window.addEventListener("hashchange", onHash);
        return lambda { window.removeEventListener("hashchange", onHash); };
    }, []);

    useEffect(lambda {
        interval = setInterval(lambda { if live { tick = int(Date.now()); } }, 8000);
        return lambda { clearInterval(interval); };
    }, [live]);

    page = route[0] if len(route) > 0 else "home";

    <div className="shell">
        <nav className="side" aria-label="Sections">
            <div className="brand">Skill Forge</div>
            <a href="#/" className={"nav" + (" active" if page == "home" else "")}>Overview</a>
            <a href="#/forge" className={"nav" + (" active" if page == "forge" else "")}>Live run<span className="count-live">live</span></a>
            <a href="#/decisions" className={"nav" + (" active" if page == "decisions" else "")}>
                Decisions{(<span className="badge">{openCount}</span>) if openCount > 0 else None}
            </a>
            <a href="#/skills" className={"nav" + (" active" if page == "skills" else "")}>Skills</a>
            <div className="nav-sep"></div>
            <div className="label" style={{"padding": "0 10px 4px"}}>Lab notebook</div>
            <a href="#/experiments" className={"nav" + (" active" if page == "experiments" or page == "exp" or page == "run" else "")}>Past experiments</a>
            <a href="#/areas" className={"nav" + (" active" if page == "areas" or page == "area" else "")}>Test library</a>
            <div className="side-foot">
                <label title="Reload the numbers on every page every 8 seconds"><input type="checkbox" checked={live} onChange={lambda (e: ChangeEvent) { live = e.target.checked; }}/>{" auto-refresh (8 s)"}</label>
                <button onClick={refresh}>Refresh now</button>
            </div>
        </nav>
        <div className="content">
            {(<HomePage tick={tick} onGo={lambda (p: str) { go(p); }}/>) if page == "home" else None}
            {(<ForgePage exp={route[1] if len(route) > 1 else ""} tick={tick}
                onRun={lambda (e: str, batch: str, name: str) { go("run/" + e + "/" + batch + "/" + name); }}
                onPick={lambda (name: str) { go("forge/" + name); }}/>) if page == "forge" else None}
            {(<DecisionsPage tick={tick} onChanged={refresh}/>) if page == "decisions" else None}
            {(<SkillsPage tick={tick}/>) if page == "skills" else None}
            {(<div className="page"><ExperimentList tick={tick} onOpen={lambda (name: str) { go("exp/" + name); }}/></div>) if page == "experiments" else None}
            {(<div className="page"><ExperimentView exp={route[1]} tick={tick}
                onRun={lambda (batch: str, name: str) { go("run/" + route[1] + "/" + batch + "/" + name); }}
                onChanged={refresh}/></div>) if page == "exp" and len(route) > 1 else None}
            {(<div className="page">
                <p className="small clickable crumb" onClick={lambda { window.history.back(); }}>{"< back"}</p>
                <RunView exp={route[1]} batch={route[2]} name={route[3]} tick={tick}/>
              </div>) if page == "run" and len(route) > 3 else None}
            {(<div className="page"><AreaList tick={tick} onOpen={lambda (name: str) { go("area/" + name); }}/></div>) if page == "areas" else None}
            {(<div className="page"><AreaView area={route[1]} tick={tick}/></div>) if page == "area" and len(route) > 1 else None}
        </div>
    </div>
}
