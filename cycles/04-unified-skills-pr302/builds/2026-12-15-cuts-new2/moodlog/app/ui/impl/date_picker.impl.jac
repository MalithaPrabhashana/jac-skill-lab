impl iso_of(d: any) -> str {
    m = str(d.getMonth() + 1).zfill(2);
    dd = str(d.getDate()).zfill(2);
    return f"{d.getFullYear()}-{m}-{dd}";
}

impl DatePicker(
    value: str, onPick: any, marked: dict[str, str], name: str = "day", current: str = ""
) -> JsxElement {
    has field: Ref[any] = Ref();
    has picker: Ref[any] = Ref(None);
    has marks: Ref[any] = Ref(None);
    has failed: str = "";

    def mark_day(dates: any, text: any, fp: any, cell: any) {
        days: any = marks.current;
        key = iso_of(cell.dateObj);
        if days is not None and key in days {
            cell.classList.add("has-entry");
            cell.setAttribute("aria-label", cell.getAttribute("aria-label") + " (has an entry)");
            cell.title = "This day has an entry" if days[key] != current else "This entry's day";
        }
    }

    def picked(dates: any, text: str) {
        onPick(text);
    }

    async can with entry {
        marks.current = marked;
        try {
            flatpickr: any = await loadFlatpickr();
            if field.current {
                picker.current = flatpickr(
                    field.current,
                    {
                        "dateFormat": "Y-m-d",
                        "defaultDate": value,
                        "allowInput": True,
                        "disableMobile": True,
                        "onChange": picked,
                        "onDayCreate": mark_day,
                    },
                );
            }
        } except Exception as err {
            failed = str(err);
        }
    }

    can with [marked] entry {
        marks.current = marked;
        if picker.current {
            picker.current.redraw();
        }
    }

    can with [value] entry {
        if picker.current and picker.current.input.value != value {
            picker.current.setDate(value, False);
        }
    }

    can with exit {
        if picker.current {
            picker.current.destroy();
            picker.current = None;
        }
    }

    if failed != "" {
        return <span className="date-fallback">
            <input
                name={name}
                type="date"
                value={value}
                onInput={lambda (e: any) { onPick(e.target.value); }}
                required={True}
            />
            <span
                className="pkg-error"
                role="alert"
            >The calendar (the flatpickr package) could not be loaded, so this is your browser's own date field and days with entries are not marked.</span>
        </span>;
    }
    return <input
        ref={field}
        name={name}
        className="date-input"
        defaultValue={value}
        onInput={lambda (e: any) { onPick(e.target.value); }}
        placeholder="YYYY-MM-DD"
        required={True}
    />;
}
