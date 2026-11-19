"""Bar charts and money formatting shared by the pages."""

import from lab { ArmStat }

def:pub money(x: float) -> str {
    return f"${x:.2f}";
}

def:pub pick(a: ArmStat, metric: str) -> float {
    return a.turns if metric == "turns" else a.cost;
}

def:pub show(v: float, metric: str) -> str {
    return str(v) if metric == "turns" else money(v);
}

def:pub width(v: float, top: float) -> str {
    return str(round(v * 100 / top, 2) if top > 0 else 0) + "%";
}

def:pub Bars(title: str, arms: list[ArmStat], metric: str) -> JsxElement {
    top = 0.0;
    for a in arms {
        if pick(a, metric) > top {
            top = pick(a, metric);
        }
    }
    <div className="chart">
        <h4>{title}</h4>
        {[
            <div key={a.level + a.arm} className="row">
                <span className="label">{a.arm}</span>
                <span className="track"><span className="bar" style={{"width": width(pick(a, metric), top)}}></span></span>
                <span className="value">{show(pick(a, metric), metric)}</span>
            </div>
            for a in arms
        ]}
    </div>
}
