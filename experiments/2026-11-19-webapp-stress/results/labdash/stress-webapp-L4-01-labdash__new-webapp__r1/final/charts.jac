def:pub BarChart(title: str, bars: list[tuple[str, float, str]]) -> JsxElement {
    maxVal = 0.0;
    for b in bars {
        if b[1] > maxVal {
            maxVal = b[1];
        }
    }

    <div class="chart">
        <p class="chart-title">{title}</p>
        {[
            <div class="chart-row" key={b[0]}>
                <span class="chart-label">{b[0]}</span>
                <div class="bar-track">
                    <div
                        class="bar"
                        style={{"width": f"{(b[1] / maxVal * 100) if maxVal > 0 else 0}%"}}
                    ></div>
                </div>
                <span class="chart-value">{b[2]}</span>
            </div>
            for b in bars
        ]}
    </div>
}
