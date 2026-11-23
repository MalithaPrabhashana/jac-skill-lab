"""Dashboard shell: navigation kept in the URL hash, and a poll that refreshes every view.

Routes: #/ (experiments), #/exp/<exp>, #/run/<exp>/<batch>/<run>, #/areas, #/area/<area>.
"""

import from "react" { useEffect }
import from .Experiments { ExperimentList, ExperimentView }
import from .Run { RunView }
import from .Areas { AreaList, AreaView }
import from .Forge { ForgePage }

def:pub DashboardApp -> JsxElement {
    has route: list[str] = [],
        tick: int = 0,
        live: bool = True;

    def readHash -> None {
        h = window.location.hash.replace("#/", "").replace("#", "");
        route = [p for p in h.split("/") if p];
    }

    def go(path: str) -> None {
        window.location.hash = "#/" + path;
    }

    def refresh -> None {
        tick = int(Date.now());
    }

    can with entry {
        readHash();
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

    page = route[0] if len(route) > 0 else "";

    <div className="shell">
        <header>
            <span className="brand clickable" onClick={lambda { go(""); }}>jac-skill-lab</span>
            <nav>
                <span className={"clickable" + (" active" if page == "" or page == "exp" or page == "run" else "")} onClick={lambda { go(""); }}>Experiments</span>
                <span className={"clickable" + (" active" if page == "forge" else "")} onClick={lambda { go("forge"); }}>Forge</span>
                <span className={"clickable" + (" active" if page == "areas" or page == "area" else "")} onClick={lambda { go("areas"); }}>Areas</span>
            </nav>
            <label className="small">
                <input type="checkbox" checked={live} onChange={lambda (e: ChangeEvent) { live = e.target.checked; }}/>
                {" live (every 8 s)"}
            </label>
            <button onClick={refresh}>Refresh</button>
        </header>
        <main>
            {(<ExperimentList tick={tick} onOpen={lambda (name: str) { go("exp/" + name); }}/>) if page == "" else None}
            {(<ExperimentView exp={route[1]} tick={tick}
                onRun={lambda (batch: str, name: str) { go("run/" + route[1] + "/" + batch + "/" + name); }}
                onChanged={refresh}/>) if page == "exp" and len(route) > 1 else None}
            {(<div>
                <p className="small clickable crumb" onClick={lambda { go("exp/" + route[1]); }}>{"< " + route[1]}</p>
                <RunView exp={route[1]} batch={route[2]} name={route[3]} tick={tick}/>
              </div>) if page == "run" and len(route) > 3 else None}
            {(<ForgePage exp={route[1] if len(route) > 1 else ""} tick={tick}
                onRun={lambda (e: str, batch: str, name: str) { go("run/" + e + "/" + batch + "/" + name); }}
                onPick={lambda (name: str) { go("forge/" + name); }}/>) if page == "forge" else None}
            {(<AreaList tick={tick} onOpen={lambda (name: str) { go("area/" + name); }}/>) if page == "areas" else None}
            {(<AreaView area={route[1]} tick={tick}/>) if page == "area" and len(route) > 1 else None}
        </main>
    </div>
}
