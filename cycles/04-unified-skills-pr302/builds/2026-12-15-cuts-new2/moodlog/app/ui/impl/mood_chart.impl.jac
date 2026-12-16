impl MoodChart(entries: list[EntryView], days: int = 30) -> JsxElement {
    has canvas: Ref[any] = Ref();
    has chart: Ref[any] = Ref(None);
    has failed: str = "";

    async can with [entries, days] entry {
        span = days_back(days);
        by_day: dict[str, EntryView] = {};
        for e in entries {
            by_day[e.day] = e;
        }
        shown = [by_day[d] if d in by_day else None for d in span];
        points: list[any] = [e.mood if e is not None else JsNull for e in shown];
        colours: list[str] = [
            MOOD_COLOURS[e.mood] if e is not None else MOOD_COLOURS[0]
            for e in shown
        ];

        def title_of(items: any) -> str {
            return str(span[int(items[0].dataIndex)]);
        }

        def label_of(item: any) -> str {
            e = shown[int(item.dataIndex)];
            return f"Mood {e.mood}/5 · {mood_label(e.mood)}" if e is not None else "";
        }

        def tags_of(item: any) -> str {
            e = shown[int(item.dataIndex)];
            if e is None {
                return "";
            }
            return ("Tags: " + " ".join(["#" + t for t in e.tags])) if e.tags else "No tags";
        }

        def tick_of(value: any) -> str {
            v = int(value);
            return f"{v} {mood_label(v)}" if v >= 1 and v <= 5 else "";
        }

        def open_point(evt: any, active: any) {
            if active.length > 0 {
                e = shown[int(active[0].index)];
                if e is not None {
                    navigate("/entry/" + e.id);
                }
            }
        }

        def pointer(evt: any, active: any) {
            evt.native.target.style.cursor = "pointer" if active.length > 0 else "default";
        }

        config: dict[str, any] = {
            "type": "line",
            "data": {
                "labels": [d[5:] for d in span],
                "datasets": [
                    {
                        "label": "Mood",
                        "data": points,
                        "spanGaps": True,
                        "borderColor": "#3d6ee8",
                        "backgroundColor": "rgba(61, 110, 232, 0.12)",
                        "fill": True,
                        "tension": 0.3,
                        "cubicInterpolationMode": "monotone",
                        "clip": 12,
                        "pointRadius": 6,
                        "pointHoverRadius": 9,
                        "pointBackgroundColor": colours,
                        "pointBorderColor": "#ffffff",
                        "pointBorderWidth": 2,
                    },
                ],
            },
            "options": {
                "responsive": True,
                "maintainAspectRatio": False,
                "layout": {"padding": {"top": 12, "right": 12}},
                "animation": False,
                "interaction": {"mode": "nearest", "intersect": True},
                "onClick": open_point,
                "onHover": pointer,
                "scales": {
                    "y": {"min": 1, "max": 5, "ticks": {"stepSize": 1, "callback": tick_of}},
                    "x": {"ticks": {"maxRotation": 0, "autoSkip": True, "maxTicksLimit": 10}},
                },
                "plugins": {
                    "legend": {"display": False},
                    "tooltip": {
                        "callbacks": {"title": title_of, "label": label_of, "afterLabel": tags_of},
                    },
                },
            },
        };
        try {
            Chart: any = await loadChart();
            if chart.current {
                chart.current.destroy();
            }
            if canvas.current {
                chart.current = new(Chart, canvas.current, config);
            }
            failed = "";
        } except Exception as err {
            failed = str(err);
        }
    }

    can with exit {
        if chart.current {
            chart.current.destroy();
            chart.current = None;
        }
    }

    return <div className="chart-box">
        {<p
            className="pkg-error"
            role="alert"
        >The chart could not be drawn because the chart.js package failed to load. Your entries are safe: they are listed on the Entries page. Reload to try again.</p>
            if failed != ""
            else None}
        <div className={"chart-wrap hidden" if failed != "" else "chart-wrap"}>
            <canvas ref={canvas} aria-label={f"Mood over the last {days} days"} role="img" />
        </div>
    </div>;
}
