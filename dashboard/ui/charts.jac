"""Bar charts of final-exam results. Bars are colored by arm family (no skill, today's skills,
new skill, draft), and every bar carries its arm name and value, so color is never the only cue."""

import from models { ArmStat }
import from .parts { money }

def:pub family(arm: str) -> str {
    if arm.startswith("none") {
        return "none";
    } elif arm.startswith("today") {
        return "today";
    } elif arm.startswith("new") {
        return "new";
    }
    return "draft";
}

def:pub value_of(a: ArmStat, metric: str) -> float {
    return a.turns if metric == "turns" else a.cost;
}

def:pub label_of(v: float, metric: str) -> str {
    return str(v) if metric == "turns" else money(v);
}

def:pub top_of(stats: list[ArmStat], metric: str) -> float {
    top = 0.0;
    for a in stats {
        v = value_of(a, metric);
        if v > top {
            top = v;
        }
    }
    return top;
}

def:pub width_of(v: float, top: float) -> str {
    return str(int(v * 100 / top) if top > 0 else 0) + "%";
}

"""One bar per arm. `top` fixes the scale so several charts can be compared (0: own max)."""
def:pub ArmBars(title: str, stats: list[ArmStat], metric: str, top: float = 0.0) -> JsxElement {
    scale = top if top > 0 else top_of(stats, metric);
    <div className="chart">
        <div className="chart-title">{title}</div>
        {[
            <div key={a.level + a.arm} className="bar-row"
                title={a.arm + ": " + label_of(value_of(a, metric), metric) + " (" + str(a.runs) + " runs, " + str(a.passes) + " passed)"}>
                <span className="bar-label">{a.arm}</span>
                <span className="bar-track">
                    <span className={"bar fam-" + family(a.arm)} style={{"width": width_of(value_of(a, metric), scale)}}></span>
                </span>
                <span className="bar-value">{label_of(value_of(a, metric), metric)}</span>
            </div>
            for a in stats
        ]}
    </div>
}

"""Turns per run for each level, on one shared scale."""
def:pub LevelBars(stats: list[ArmStat]) -> JsxElement {
    levels: list[str] = [];
    for a in stats {
        if a.level not in levels {
            levels.append(a.level);
        }
    }
    top = top_of(stats, "turns");
    <div className="chart-grid">
        {[
            <ArmBars key={lv} title={lv + ", turns per run"} stats={[a for a in stats if a.level == lv]} metric="turns" top={top}/>
            for lv in levels
        ]}
    </div>
}

def:pub Legend(arms: list[str] = []) -> JsxElement {
    fams = [family(a) for a in arms];
    show = lambda (f: str) -> bool { return len(arms) == 0 or f in fams; };
    <div className="legend small">
        {(<span><span className="swatch fam-none"></span>no skill</span>) if show("none") else None}
        {(<span><span className="swatch fam-today"></span>today's skills</span>) if show("today") else None}
        {(<span><span className="swatch fam-new"></span>new skill</span>) if show("new") else None}
        {(<span><span className="swatch fam-draft"></span>draft or other version</span>) if show("draft") else None}
    </div>
}
