impl short_day(day: str) -> str {
    months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    parts = day.split("-");
    if len(parts) != 3 {
        return day;
    }
    return months[int(parts[1]) - 1] + " " + str(int(parts[2]));
}

impl StatTile(label: str, value: str, note: str) -> JsxElement {
    return <div className="card stat-tile">
        <div className="small muted">{label}</div>
        <div className="stat-value">{value}</div>
        {<div className="small muted">{note}</div> if note != "" else None}
    </div>;
}

impl DayBars(days: list[DayStat], metric: str, title: str) -> JsxElement {
    has hover: int = -1;

    w = 560.0;
    h = 170.0;
    left = 56.0;
    bottom = 22.0;
    top = 10.0;
    plot_h = h - bottom - top;
    n = len(days);
    slot = (w - left) / (n if n > 0 else 1);
    bar_w = max(2.0, slot - 3.0);
    values = [
        (d.score if d.answers > 0 else 0.0) if metric == "score" else float(d.quizzes)
        for d in days
    ];
    peak = 1.0 if metric == "score" else max(1.0, max(values) if n > 0 else 1.0);
    has_data = len([d for d in days if d.quizzes > 0]) > 0;

    def label_of(i: int) -> str {
        d = days[i];
        if metric == "score" {
            if d.answers == 0 {
                return short_day(d.day) + ": no answers";
            }
            return short_day(d.day)
                + ": average score "
                + str(round(d.score * 100))
                + "% over "
                + str(d.answers)
                + " answers";
        }
        return short_day(d.day)
            + ": "
            + str(d.quizzes)
            + (" quiz" if d.quizzes == 1 else " quizzes");
    }

    ticks = [0.0, 0.5, 1.0] if metric == "score" else [0.0, peak];
    grid = [
        <g key={"t" + str(t)}>
            <line
                x1={left}
                x2={w}
                y1={top + plot_h - t / peak * plot_h}
                y2={top + plot_h - t / peak * plot_h}
                className="chart-grid"
            />
            <text
                x={left - 6}
                y={top + plot_h - t / peak * plot_h + 4}
                textAnchor="end"
                className="chart-axis"
            >{(str(round(t * 100)) + "%") if metric == "score" else str(round(t))}</text>
        </g>
        for t in ticks
    ];

    bars = [];
    for i in range(n) {
        v = values[i];
        bh = v / peak * plot_h;
        x = left + i * slot + 1.5;
        bars.append(
            <g
                key={days[i].day}
                onMouseEnter={lambda { hover = i; }}
                onMouseLeave={lambda { hover = -1; }}
            >
                <rect x={left + i * slot} y={top} width={slot} height={plot_h} fill="transparent" />
                {<rect
                    x={x}
                    y={top + plot_h - bh}
                    width={bar_w}
                    height={bh}
                    rx={min(3.0, bar_w / 2)}
                    className={"chart-bar" + (" hot" if hover == i else "")}
                />
                    if bh > 0.0
                    else None}
                <title>{label_of(i)}</title>
            </g>,
        );
    }

    marks = [0, n - 1] if n > 1 else [0];
    axis = [
        <text
            key={"x" + str(i)}
            x={left + i * slot + slot / 2}
            y={h - 6}
            textAnchor={"start" if i == 0 else "end"}
            className="chart-axis"
        >{short_day(days[i].day)}</text>
        for i in marks
        if n > 0
    ];

    readout = label_of(hover)
        if hover >= 0 and hover < n
        else ("Last " + str(n) + " days · hover a bar for details");

    return <div className="card chart-card">
        <div className="row">
            <h3 className="spacer" style={{"margin": "0"}}>{title}</h3>
            <span className="small muted">{readout}</span>
        </div>
        {<svg
            viewBox={"0 0 " + str(w) + " " + str(h)}
            className="chart-svg"
            role="img"
            aria-label={title}
        >
            {grid}
            <line x1={left} x2={w} y1={top + plot_h} y2={top + plot_h} className="chart-base" />
            {bars}
            {axis}
        </svg>
            if has_data
            else <p
                className="muted small"
                style={{"padding": "1.5rem 0", "textAlign": "center"}}
            >No quizzes in the last {n} days yet. Finish a quiz and it shows up here.</p>}
    </div>;
}
