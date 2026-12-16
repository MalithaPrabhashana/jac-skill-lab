impl last_days(days: list[DayMood], count: int) -> list[ChartDay] {
    by_day: dict[str, DayMood] = {};
    for d in days {
        by_day[d.day] = d;
    }
    shown: list[ChartDay] = [];
    now: any = new(Date);
    for back in range(count - 1, -1, -1) {
        when: any = new(Date, now.getFullYear(), now.getMonth(), now.getDate() - back, 12);
        key = iso_of(when);
        label: str = when.toLocaleDateString("en-GB", {"day": "numeric", "month": "short"});
        found = by_day.get(key, None);
        if found is not None {
            shown = shown + [
                ChartDay(day=key, label=label, mood=found.mood, id=found.id, tags=found.tags),
            ];
        } else {
            shown = shown + [ChartDay(day=key, label=label, mood=0, id="", tags=[])];
        }
    }
    return shown;
}

impl chart_config(window_days: list[ChartDay]) -> dict[str, any] {
    values: list[any] = [(d.mood if d.mood > 0 else JsNull) for d in window_days];
    colors = [mood_color(d.mood) for d in window_days];

    def tooltip_title(items: any) -> str {
        i: int = items[0].dataIndex;
        return pretty_day(window_days[i].day);
    }

    def tooltip_lines(item: any) -> list[str] {
        d = window_days[item.dataIndex];
        tags = ("Tags: " + ", ".join(["#" + t for t in d.tags]) if len(d.tags) > 0 else "No tags");
        return [f"Mood {d.mood} of 5 · {mood_name(d.mood)}", tags, "Click to open"];
    }

    def mood_tick(value: any) -> str {
        f: float = float(value);
        v: int = int(f);
        return f"{mood_face(v)} {v}" if float(v) == f and 1 <= v and v <= 5 else "";
    }

    def gap_dash(ctx: any) -> any {
        return [4, 4] if ctx.p0.skip or ctx.p1.skip else None;
    }

    def open_point(evt: any, elements: any) {
        if len(elements) > 0 {
            i: int = elements[0].index;
            d = window_days[i];
            if d.id != "" {
                navigate(f"/entry/{d.id}");
            }
        }
    }

    def point_cursor(evt: any, elements: any) {
        evt.native.target.style.cursor = "pointer" if len(elements) > 0 else "default";
    }

    return {
        "type": "line",
        "data": {
            "labels": [d.label for d in window_days],
            "datasets": [
                {
                    "label": "Mood",
                    "data": values,
                    "borderColor": "#6b625a",
                    "borderWidth": 2,
                    "tension": 0.3,
                    "cubicInterpolationMode": "monotone",
                    "spanGaps": True,
                    "segment": {"borderDash": gap_dash},
                    "pointRadius": 5,
                    "pointHoverRadius": 8,
                    "pointHitRadius": 14,
                    "pointBackgroundColor": colors,
                    "pointBorderColor": "#ffffff",
                    "pointBorderWidth": 2,
                    "pointHoverBorderWidth": 2,
                },
            ],
        },
        "options": {
            "responsive": True,
            "maintainAspectRatio": False,
            "animation": {"duration": 250},
            "interaction": {"mode": "nearest", "intersect": True},
            "onClick": open_point,
            "onHover": point_cursor,
            "scales": {
                "y": {
                    "min": 0.6,
                    "max": 5.4,
                    "ticks": {"stepSize": 1, "callback": mood_tick, "color": "#7a7168"},
                    "grid": {"color": "#efe9e1"},
                    "border": {"display": False},
                },
                "x": {
                    "ticks": {
                        "maxRotation": 0,
                        "autoSkip": True,
                        "maxTicksLimit": 8,
                        "color": "#7a7168",
                    },
                    "grid": {"display": False},
                },
            },
            "plugins": {
                "legend": {"display": False},
                "tooltip": {
                    "displayColors": False,
                    "backgroundColor": "rgba(42, 38, 34, 0.92)",
                    "padding": 10,
                    "callbacks": {"title": tooltip_title, "label": tooltip_lines},
                },
            },
        },
    };
}

impl draw_chart(lib: any, canvas: any, window_days: list[ChartDay]) -> any {
    return new(lib, canvas, chart_config(window_days));
}

impl MoodTable(window_days: list[ChartDay]) -> JsxElement {
    kept = [d for d in reversed(window_days) if d.mood > 0];
    return <table className="mood-table">
        <thead>
            <tr><th scope="col">Day</th><th scope="col">Mood</th><th scope="col">Tags</th></tr>
        </thead>
        <tbody>
            {[
                <tr key={d.day}>
                    <td><Link to={f"/entry/{d.id}"}>{pretty_day(d.day)}</Link></td>
                    <td>{mood_face(d.mood)} {d.mood} · {mood_name(d.mood)}</td>
                    <td>{", ".join(["#" + t for t in d.tags]) if len(d.tags) > 0 else "—"}</td>
                </tr>
                for d in kept
            ]}
        </tbody>
    </table>;
}

impl MoodChart(days: list[DayMood]) -> JsxElement {
    lib = use_loaded(loadChart);
    has canvas: Ref[any] = Ref(None);
    has chart: Ref[any] = Ref(None);
    has problem: str = "";

    ready = lib.ready;
    window_days = last_days(days, 30);
    filled = len([d for d in window_days if d.mood > 0]);

    can with [ready, days] entry {
        if chart.current is not None {
            chart.current.destroy();
            chart.current = None;
        }
        if ready and canvas.current is not None {
            try {
                chart.current = draw_chart(lib.lib, canvas.current, last_days(days, 30));
                problem = "";
            } except Exception as e {
                problem = str(e).removeprefix("Error: ");
            }
        }
    }

    can with exit {
        if chart.current is not None {
            chart.current.destroy();
            chart.current = None;
        }
    }

    failed = lib.failed if lib.failed != "" else problem;

    return <section className="mood-chart" aria-label="Mood over the last 30 days">
        <div className="chart-head">
            <h2>Mood, last 30 days</h2>
            <span
                className="hint"
            >{filled} of 30 days written{" · hover a point for its tags, click to open it"
                    if failed == "" and filled > 0
                    else ""}</span>
        </div>
        {<p
            className="muted chart-empty"
        >No entries in the last 30 days yet. Your chart fills in as you write.</p>
            if filled == 0
            else (
                <div>
                    <LibProblem
                        what="The mood chart"
                        detail={failed}
                        fallback="Your last 30 days are listed in the table below."
                    />
                    <MoodTable window_days={window_days} />
                </div>
                    if failed != ""
                    else <div>
                        <div className="chart-box">
                            <canvas
                                ref={canvas}
                                role="img"
                                aria-label={f"Line chart of mood from 1 to 5 for the last 30 days, {filled} days with entries"}
                            />
                            {<p className="muted chart-loading">Loading chart…</p>
                                if not ready
                                else None}
                        </div>
                        <details className="table-view">
                            <summary>Show as a table</summary>
                            <MoodTable window_days={window_days} />
                        </details>
                    </div>
            )}
    </section>;
}
