// The line chart of mood over the last 30 days, drawn with chart.js.

import { loadChart } from "./loaders";

export interface DayPoint {
    date: string;
    label: string;
    mood: number | null;
    tags: string[];
    id: string;
}

export interface DrawnChart {
    destroy(): void;
}

const WORDS = ["", "Awful", "Low", "Okay", "Good", "Great"];
const LINE = "#4f6bed";
const INK = "#22252b";
const MUTED = "#6b7079";
const GRID = "#ecebe7";

export async function drawMoodChart(
    canvas: HTMLCanvasElement,
    days: DayPoint[],
    onPick: (id: string) => void,
): Promise<DrawnChart> {
    const Chart = await loadChart();
    days = Array.from(days, (d) => ({
        date: String(d.date),
        label: String(d.label),
        mood: typeof d.mood === "number" ? d.mood : null,
        tags: Array.from(d.tags ?? [], String),
        id: String(d.id ?? ""),
    }));
    const logged = days.map((d, x) => ({ ...d, x })).filter((d) => d.mood !== null);
    const chart = new Chart(canvas, {
        type: "line",
        data: {
            datasets: [
                {
                    label: "Mood",
                    data: logged.map((d) => ({ x: d.x, y: d.mood as number })),
                    borderColor: LINE,
                    backgroundColor: LINE,
                    borderWidth: 2,
                    pointRadius: 4,
                    pointHoverRadius: 6,
                    pointHitRadius: 12,
                    pointBorderColor: "#ffffff",
                    pointBorderWidth: 2,
                    cubicInterpolationMode: "monotone",
                    segment: {
                        borderDash: (ctx) => (ctx.p1.parsed.x - ctx.p0.parsed.x > 1 ? [4, 4] : undefined),
                    },
                },
            ],
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            animation: false,
            interaction: { mode: "nearest", axis: "x", intersect: false },
            onHover: (event, active) => {
                const target = event.native?.target as HTMLElement | undefined;
                if (target) target.style.cursor = active.length ? "pointer" : "default";
            },
            onClick: (_event, active) => {
                if (active.length) {
                    const day = logged[active[0].index];
                    if (day && day.id) onPick(day.id);
                }
            },
            scales: {
                y: {
                    min: 0.5,
                    max: 5.5,
                    afterBuildTicks: (axis) => {
                        axis.ticks = [1, 2, 3, 4, 5].map((value) => ({ value }));
                    },
                    ticks: { color: MUTED, callback: (v) => `${v} ${WORDS[Number(v)] ?? ""}` },
                    grid: { color: GRID },
                    border: { display: false },
                },
                x: {
                    type: "linear",
                    min: 0,
                    max: days.length - 1,
                    afterBuildTicks: (axis) => {
                        axis.ticks = days.map((_d, value) => ({ value })).filter((t) => (days.length - 1 - t.value) % 4 === 0);
                    },
                    ticks: { color: MUTED, maxRotation: 0, callback: (v) => days[Number(v)]?.label ?? "" },
                    grid: { display: false },
                },
            },
            plugins: {
                legend: { display: false },
                tooltip: {
                    backgroundColor: "#ffffff",
                    titleColor: MUTED,
                    bodyColor: INK,
                    borderColor: "#dcdad4",
                    borderWidth: 1,
                    padding: 10,
                    displayColors: false,
                    bodyFont: { weight: "bold" },
                    callbacks: {
                        title: (items) => logged[items[0].dataIndex]?.label ?? "",
                        label: (item) => {
                            const d = logged[item.dataIndex];
                            return d && d.mood !== null ? `Mood ${d.mood}/5 · ${WORDS[d.mood]}` : "";
                        },
                        afterLabel: (item) => {
                            const d = logged[item.dataIndex];
                            if (!d) return "";
                            return d.tags.length ? `Tags: ${d.tags.map((t) => "#" + t).join(" ")}` : "No tags";
                        },
                        footer: () => "Click to open this entry",
                    },
                    footerColor: MUTED,
                    footerFont: { weight: "normal", size: 11 },
                },
            },
        },
    });
    return { destroy: () => chart.destroy() };
}
