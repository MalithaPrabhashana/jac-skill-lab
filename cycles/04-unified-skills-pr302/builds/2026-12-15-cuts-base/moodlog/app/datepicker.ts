// A date field drawn with flatpickr, whose calendar marks the days that already have an entry.

import { loadDatePicker } from "./loaders";

export interface AttachedPicker {
    setMarked(dates: string[]): void;
    setValue(date: string): void;
    destroy(): void;
}

function isoOf(d: Date): string {
    const pad = (n: number) => String(n).padStart(2, "0");
    return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
}

export async function attachDatePicker(
    input: HTMLInputElement,
    value: string,
    marked: string[],
    onPick: (date: string) => void,
): Promise<AttachedPicker> {
    const flatpickr = await loadDatePicker();
    let days = new Set<string>(Array.from(marked ?? [], String));
    const picker = flatpickr(input, {
        dateFormat: "Y-m-d",
        allowInput: false,
        disableMobile: true,
        defaultDate: value || undefined,
        onDayCreate: (_selected, _str, _fp, dayElem) => {
            const el = dayElem as HTMLElement & { dateObj?: Date };
            if (el.dateObj && days.has(isoOf(el.dateObj))) {
                el.classList.add("has-entry");
                el.setAttribute("title", "You already have an entry for this day");
                el.setAttribute("aria-label", `${el.getAttribute("aria-label") ?? ""} (has an entry)`);
            }
        },
        onChange: (_selected, dateStr) => onPick(dateStr),
    });
    const one = Array.isArray(picker) ? picker[0] : picker;
    return {
        setMarked(dates: string[]) {
            days = new Set<string>(Array.from(dates ?? [], String));
            one.redraw();
        },
        setValue(date: string) {
            if (date !== one.input.value) one.setDate(date || [], false);
        },
        destroy() {
            one.destroy();
        },
    };
}
