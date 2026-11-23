import from ...lib.utils { cn }

def:pub Checkbox(
    id: str = "",
    checked: bool = False,
    className: str = "",
    onCheckedChange: any = None
) -> JsxElement {
    def handle_change(e: ChangeEvent) {
        if onCheckedChange {
            onCheckedChange(e.target.checked);
        }
    }

    <input
        id={id}
        type="checkbox"
        checked={checked}
        onChange={handle_change}
        className={cn("checkbox", className)}
    />
}
