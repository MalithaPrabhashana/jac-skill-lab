import from ...lib.utils { cn }

def:pub Input(
    id: str = "",
    value: str = "",
    type: str = "text",
    placeholder: str = "",
    className: str = "",
    onChange: any = None
) -> JsxElement {
    <input
        id={id}
        type={type}
        value={value}
        placeholder={placeholder}
        onChange={onChange}
        className={cn("input", className)}
    />
}
