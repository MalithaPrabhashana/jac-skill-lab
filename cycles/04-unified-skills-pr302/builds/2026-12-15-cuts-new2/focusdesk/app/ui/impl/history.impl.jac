impl HistoryPanel -> JsxElement {
    has hist: HistoryView = HistoryView();
    has loaded: bool = False;

    async can with entry {
        hist = await history(day_starts());
        loaded = True;
    }

    per_day = [
        sum([t.days[i] for t in hist.week if i < len(t.days)])
        for i in range(len(hist.day_starts))
    ];
    top_day = max(per_day + [1]);
    top_task = max([t.seconds for t in hist.week] + [1]);

    return <section class="history">
        <div class="card">
            <div class="card-head">
                <h2>Today</h2>
                <span class="total" id="today-total">
                    {span_text(hist.today_total) + " focused"}
                </span>
            </div>
            <p class="empty">
                {("No sessions yet today." if len(hist.today) == 0 else "")
                    if loaded
                    else "Loading…"}
            </p>
            <table class="sessions">
                <tbody>
                    {[
                        <tr>
                            <td class="when">{time_of(s.started_at)}</td>
                            <td class="what">{s.task_name}</td>
                            <td class="len">{span_text(s.length)}</td>
                            <td class="state">{"" if s.completed else "stopped early"}</td>
                        </tr>
                        for s in hist.today
                    ]}
                </tbody>
            </table>
        </div>
        <div class="card">
            <div class="card-head">
                <h2>Last 7 days</h2>
                <span class="total" id="week-total">{span_text(hist.week_total) + " focused"}</span>
            </div>
            <div class="days">
                {[
                    <div class="day">
                        <div class="bar-box">
                            <div
                                class="day-bar"
                                style={{"height": str(int(100.0 * per_day[i] / top_day)) + "%"}}
                            ></div>
                        </div>
                        <div class="day-total">
                            {span_text(per_day[i]) if per_day[i] > 0 else "–"}
                        </div>
                        <div class="day-name">
                            {"Today"
                                if i == len(hist.day_starts) - 1
                                else weekday_of(hist.day_starts[i])}
                        </div>
                    </div>
                    for i in range(len(hist.day_starts))
                ]}
            </div>
            <p class="empty">
                {("Nothing focused in the last 7 days." if len(hist.week) == 0 else "")
                    if loaded
                    else ""}
            </p>
            <ul class="totals">
                {[
                    <li>
                        <span class="what">{t.task_name}</span>
                        <span class="meter">
                            <span
                                class="fill"
                                style={{"width": str(int(100.0 * t.seconds / top_task)) + "%"}}
                            ></span>
                        </span>
                        <span class="len">{span_text(t.seconds)}</span>
                    </li>
                    for t in hist.week
                ]}
            </ul>
        </div>
    </section>;
}
