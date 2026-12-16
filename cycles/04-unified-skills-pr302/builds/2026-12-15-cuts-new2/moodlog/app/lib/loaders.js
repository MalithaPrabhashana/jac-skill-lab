// Each package is loaded on its own, when a page first needs it, so one that
// fails to load rejects here and the page can say so instead of going blank.

export async function loadMarked() {
    return await import("marked");
}

export async function loadChart() {
    const mod = await import("chart.js/auto");
    return mod.default;
}

export async function loadFlatpickr() {
    const [mod] = await Promise.all([import("flatpickr"), import("flatpickr/dist/flatpickr.min.css")]);
    return mod.default;
}
