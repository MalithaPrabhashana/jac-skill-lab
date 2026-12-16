impl DateField(
    value: str,
    marked: list[str],
    onPick: Callable[[str], None],
    name: str = "date",
    label: str = "Date",
) -> JsxElement {
    has problem: str = "";
    has field: Ref[any] = Ref();
    has picker: Ref[any] = Ref(None);

    can with entry {
        async def attach {
            try {
                made: any = await attachDatePicker(field.current, value, marked, onPick);
                picker.current = made;
            } except Exception as err {
                problem = failureText(err, "flatpickr");
            }
        }
        asyncio.create_task(attach());
    }

    can with [marked] entry {
        if picker.current is not None {
            picker.current.setMarked(marked);
        }
    }

    can with exit {
        if picker.current is not None {
            picker.current.destroy();
        }
    }

    return <div className="field">
        <label className="label" htmlFor={f"{name}-field"}>{label}</label>
        <input
            id={f"{name}-field"}
            ref={field}
            name={name}
            type={"date" if problem != "" else "text"}
            placeholder="YYYY-MM-DD"
            value={value}
            required
            onInput={lambda (e: any) { onPick(e.target.value); }}
        />
        {<p className="notice" role="status">
            The calendar picker is unavailable: {problem} Use your browser's date field instead; days that already have an entry are not marked.
        </p>
            if problem != ""
            else <p className="date-legend"><span
                    className="dot"
                />marks a day that already has an entry</p>}
    </div>;
}
