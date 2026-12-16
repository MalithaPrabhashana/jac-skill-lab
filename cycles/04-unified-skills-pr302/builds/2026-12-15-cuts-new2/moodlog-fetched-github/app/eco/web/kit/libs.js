// Loads Moodlog's npm libraries on demand, each into a chunk of its own, so a library that
// fails to download or start is a rejected promise the page shows a message for, never a
// blank page. A failed load is forgotten, so asking again retries it.

const loading = new Map();

function once(name, load) {
    if (!loading.has(name)) {
        const p = load().catch((err) => {
            loading.delete(name);
            const why = err && err.message ? err.message : String(err);
            throw new Error(`the ${name} package could not be loaded (${why})`);
        });
        loading.set(name, p);
    }
    return loading.get(name);
}

function escapeHtml(text) {
    return String(text)
        .replace(/&/g, "&amp;")
        .replace(/</g, "&lt;")
        .replace(/>/g, "&gt;")
        .replace(/"/g, "&quot;")
        .replace(/'/g, "&#39;");
}

function safeHref(href) {
    const h = String(href || "").trim();
    if (/^(https?:|mailto:|#|\/(?!\/))/i.test(h) || !/^[a-z][a-z0-9+.-]*:/i.test(h)) {
        return h;
    }
    return "";
}

// marked: Markdown to HTML. Raw HTML in a note is shown as text, and links only go to
// web, mail or in-page addresses, opening outside the app.
export function loadMarked() {
    return once("marked", async () => {
        const { Marked } = await import("marked");
        const md = new Marked({ gfm: true, breaks: true, async: false });
        md.use({
            renderer: {
                html({ text }) {
                    return escapeHtml(text);
                },
                link({ href, title, tokens }) {
                    const inner = this.parser.parseInline(tokens);
                    const to = safeHref(href);
                    if (!to) return inner;
                    const t = title ? ` title="${escapeHtml(title)}"` : "";
                    return `<a href="${escapeHtml(to)}"${t} target="_blank" rel="noopener noreferrer">${inner}</a>`;
                },
                image({ href, title, text }) {
                    const to = safeHref(href);
                    if (!to) return escapeHtml(text);
                    const t = title ? ` title="${escapeHtml(title)}"` : "";
                    return `<img src="${escapeHtml(to)}" alt="${escapeHtml(text)}"${t} loading="lazy">`;
                },
            },
        });
        return (text) => md.parse(String(text || ""));
    });
}

// chart.js: the Chart class with every chart type, scale and plugin registered.
export function loadChart() {
    return once("chart.js", async () => {
        const m = await import("chart.js/auto");
        return m.default || m.Chart;
    });
}

// flatpickr: the date picker, with its style sheet.
export function loadFlatpickr() {
    return once("flatpickr", async () => {
        const [m] = await Promise.all([
            import("flatpickr"),
            import("flatpickr/dist/flatpickr.min.css"),
        ]);
        return m.default;
    });
}
