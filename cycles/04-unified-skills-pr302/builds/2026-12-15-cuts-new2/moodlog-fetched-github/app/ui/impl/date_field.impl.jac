impl mark_day(marks: dict[str, DayMood], day_elem: any) {
    key = iso_of(day_elem.dateObj);
    found = marks.get(key, None);
    if found is not None {
        day_elem.classList.add("has-entry");
        day_elem.style.setProperty("--mood", mood_color(found.mood));
        tags = (" · " + ", ".join(["#" + t for t in found.tags])) if len(found.tags) > 0 else "";
        day_elem.title = f"Has an entry: mood {found.mood} · {mood_name(found.mood)}{tags}";
        day_elem.setAttribute("aria-label", day_elem.getAttribute("aria-label") + ", has an entry");
    }
}

impl DateField(
    id: str, value: str, onPick: Callable[[str], None], days: list[DayMood]
) -> JsxElement {
    lib = use_loaded(loadFlatpickr);
    has box: Ref[any] = Ref(None);
    has picker: Ref[any] = Ref(None);
    has marks: Ref[dict[str, DayMood]] = Ref();
    has problem: str = "";

    ready = lib.ready;
    marks.current = {d.day: d for d in days};

    can with [ready] entry {
        if ready and box.current is not None and picker.current is None {
            def picked(dates: any, text: str) {
                onPick(text);
            }
            def created(dates: any, text: str, fp: any, day_elem: any) {
                current = marks.current;
                if current is not None {
                    mark_day(current, day_elem);
                }
            }
            try {
                picker.current = lib.lib(
                    box.current,
                    {
                        "dateFormat": "Y-m-d",
                        "allowInput": True,
                        "defaultDate": value,
                        "disableMobile": True,
                        "onChange": picked,
                        "onDayCreate": created,
                    },
                );
            } except Exception as e {
                problem = str(e).removeprefix("Error: ");
            }
        }
    }

    can with exit {
        if picker.current is not None {
            picker.current.destroy();
            picker.current = None;
        }
    }

    can with [value] entry {
        fp = picker.current;
        if fp is not None and box.current is not None and box.current.value != value {
            fp.setDate(value, False);
        }
    }

    can with [days] entry {
        fp = picker.current;
        if fp is not None {
            fp.redraw();
        }
    }

    failed = lib.failed if lib.failed != "" else problem;

    if failed != "" {
        return <div>
            <input
                id={id}
                type="date"
                value={value}
                required={True}
                onInput={lambda (e: any) { onPick(e.target.value); }}
            />
            <LibProblem
                what="The date picker"
                detail={failed}
                fallback="Your browser's own date field is used instead, without the marks for days you have written."
            />
        </div>;
    }
    return <div className="date-field">
        <input
            id={id}
            ref={box}
            type="text"
            className="date-input"
            defaultValue={value}
            placeholder="YYYY-MM-DD"
            autoComplete="off"
            onInput={lambda (e: any) { onPick(e.target.value); }}
        />
        <span className="hint date-legend"><span
                className="dot"
                aria-hidden="true"
            /> marks a day that already has an entry</span>
    </div>;
}
