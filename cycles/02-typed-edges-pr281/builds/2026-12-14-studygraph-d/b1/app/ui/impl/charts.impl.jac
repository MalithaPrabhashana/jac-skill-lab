impl short_day(day: str) -> str {
    months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    parts = day.split("-");
    return f"{months[int(parts[1]) - 1]} {int(parts[2])}";
}

impl QuizChart(days: list[DayStat], title: str = "Quizzes taken, last 30 days") -> JsxElement {
    has hover: int = -1;
    has as_table: bool = False;

    width = 720.0;
    height = 210.0;
    left = 30.0;
    bottom = 26.0;
    top = 12.0;
    plot_w = width - left - 8.0;
    plot_h = height - top - bottom;
    most = max([d.quizzes for d in days] + [1]);
    ticks = [0, most] if most <= 2 else [0, (most + 1) // 2, most];
    slot = plot_w / max(len(days), 1);
    bar_w = max(4.0, min(16.0, slot - 4.0));
    total = sum([d.quizzes for d in days]);

    bars: list[JsxElement] = [];
    for (i, d) in enumerate(days) {
        x = left + i * slot + (slot - bar_w) / 2;
        h = plot_h * d.quizzes / most;
        bars.append(
            <g key={d.day}>
                {<rect
                    x={x}
                    y={top + plot_h - h}
                    width={bar_w}
                    height={h}
                    rx={3}
                    className="bar"
                    opacity={0.55 if hover >= 0 and hover != i else 1}
                />
                    if d.quizzes > 0
                    else <rect
                        x={x}
                        y={top + plot_h - 2}
                        width={bar_w}
                        height={2}
                        rx={1}
                        className="bar empty"
                    />}
                <rect
                    x={left + i * slot}
                    y={top}
                    width={slot}
                    height={plot_h}
                    fill="transparent"
                    onMouseEnter={lambda { hover = i; }}
                    onMouseLeave={lambda { hover = -1; }}
                />
            </g>,
        );
    }

    tip: JsxElement | None = None;
    if hover >= 0 and hover < len(days) {
        d = days[hover];
        pct_left = (left + hover * slot + slot / 2) / width * 100;
        tip = <div
            className="card"
            role="tooltip"
            style={{"position": "absolute", "top": "0", "left": f"{pct_left}%", "transform": "translate(-100%, -100%)" if pct_left > 75 else ("translate(0, -100%)" if pct_left < 25 else "translate(-50%, -100%)"), "padding": "6px 10px", "pointerEvents": "none", "whiteSpace": "nowrap", "fontSize": "0.82rem"}}
        ><b>{short_day(d.day)}</b> · {d.quizzes} {"quiz"
                if d.quizzes == 1
                else "quizzes"}{f" · avg {int(round(d.average * 100))}%"
                if d.questions > 0
                else ""}</div>;
    }

    active = [d for d in days if d.quizzes > 0];
    return <div className="card chart">
        <div className="row between" style={{"marginBottom": "8px"}}>
            <div>
                <h3 style={{"margin": "0"}}>{title}</h3>
                <span className="small muted">{total} {"quiz"
                        if total == 1
                        else "quizzes"} in 30 days</span>
            </div>
            <button className="btn small ghost" onClick={lambda { as_table = not as_table; }}>
                {"Show chart" if as_table else "Table view"}
            </button>
        </div>
        {(
            <table className="small" style={{"width": "100%", "borderCollapse": "collapse"}}>
                <thead>
                    <tr>
                        <th style={{"textAlign": "left"}}>Day</th>
                        <th style={{"textAlign": "right"}}>Quizzes</th>
                        <th style={{"textAlign": "right"}}>Questions</th>
                        <th style={{"textAlign": "right"}}>Avg score</th>
                    </tr>
                </thead>
                <tbody>
                    {[
                        <tr key={d.day}>
                            <td>{short_day(d.day)}</td>
                            <td style={{"textAlign": "right"}}>{d.quizzes}</td>
                            <td style={{"textAlign": "right"}}>{d.questions}</td>
                            <td style={{"textAlign": "right"}}>
                                {f"{int(round(d.average * 100))}%"}
                            </td>
                        </tr>
                        for d in active
                    ]}
                </tbody>
            </table>
                if active
                else <p className="muted small">No quizzes in the last 30 days yet.</p>
        )
            if as_table
            else <div className="chart-scroll">
                <div className="chart-plot">
                    {tip}
                    <svg
                        viewBox={f"0 0 {width} {height}"}
                        role="img"
                        aria-label={f"{title}: {total} quizzes"}
                    >
                        {[
                            <g key={str(t)}>
                                <line
                                    x1={left}
                                    x2={width - 8}
                                    y1={top + plot_h - plot_h * t / most}
                                    y2={top + plot_h - plot_h * t / most}
                                    className="gridline"
                                />
                                <text
                                    x={left - 8}
                                    y={top + plot_h - plot_h * t / most + 4}
                                    textAnchor="end"
                                    className="axis"
                                >{t}</text>
                            </g>
                            for t in ticks
                        ]}
                        {bars}
                        {[
                            <text
                                key={d.day + "l"}
                                x={left + i * slot + slot / 2}
                                y={height - 6}
                                textAnchor="middle"
                                className="axis"
                            >{short_day(d.day)}</text>
                            for (i, d) in enumerate(days)
                            if i % 7 == 1 or i == len(days) - 1
                        ]}
                    </svg>
                </div>
            </div>}
    </div>;
}

impl StudyStrip(days: list[DayStat]) -> JsxElement {
    return <div
        className="row"
        style={{"gap": "4px", "flexWrap": "nowrap", "overflowX": "auto"}}
        aria-label="Study days in the last 30 days"
    >
        {[
            <span
                key={d.day}
                title={short_day(d.day) + (": studied" if d.active else ": no study")}
                style={{"width": "14px", "height": "14px", "borderRadius": "4px", "flexShrink": "0", "background": "var(--accent)" if d.active else "var(--panel-2)", "border": "1px solid var(--border)"}}
            />
            for d in days
        ]}
    </div>;
}
