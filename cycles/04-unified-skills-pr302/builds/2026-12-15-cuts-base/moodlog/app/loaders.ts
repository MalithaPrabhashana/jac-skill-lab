// The npm packages the pages use, each loaded on its own when first needed, so that a
// package that fails to load leaves the rest of the app working and can be reported.

export type RenderMarkdown = (text: string) => string;

function escapeHtml(text: string): string {
    return text
        .replace(/&/g, "&amp;")
        .replace(/</g, "&lt;")
        .replace(/>/g, "&gt;")
        .replace(/"/g, "&quot;");
}

const UNSAFE_URL = /^\s*(javascript|vbscript|data):/i;

let markdown: Promise<RenderMarkdown> | null = null;

export function loadMarkdown(): Promise<RenderMarkdown> {
    if (markdown === null) {
        markdown = import("marked").then(({ Marked }) => {
            const md = new Marked({
                gfm: true,
                breaks: true,
                async: false,
                renderer: {
                    html({ text }) {
                        return escapeHtml(text);
                    },
                },
                walkTokens(token) {
                    if ((token.type === "link" || token.type === "image") && UNSAFE_URL.test(token.href)) {
                        token.href = "#";
                    }
                },
            });
            return (text: string) => md.parse(text) as string;
        });
        markdown.catch(() => {
            markdown = null;
        });
    }
    return markdown;
}

export function failureText(err: unknown, pkg: string): string {
    const why = err instanceof Error ? err.message : String(err);
    return `The "${pkg}" package could not be loaded (${why}).`;
}

let charts: Promise<typeof import("chart.js/auto").default> | null = null;

export function loadChart(): Promise<typeof import("chart.js/auto").default> {
    if (charts === null) {
        charts = import("chart.js/auto").then((m) => m.default);
        charts.catch(() => {
            charts = null;
        });
    }
    return charts;
}

let pickers: Promise<typeof import("flatpickr").default> | null = null;

export function loadDatePicker(): Promise<typeof import("flatpickr").default> {
    if (pickers === null) {
        pickers = Promise.all([import("flatpickr"), import("flatpickr/dist/flatpickr.min.css")]).then(
            ([m]) => m.default,
        );
        pickers.catch(() => {
            pickers = null;
        });
    }
    return pickers;
}
