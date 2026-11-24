import from ...lib.utils { cn }

def:pub Button(
    children: any = None,
    variant: str = "default",
    size: str = "default",
    type: str = "button",
    className: str = "",
    onClick: any = None,
    disabled: bool = False
) -> JsxElement {
    <button
        type={type}
        disabled={disabled}
        onClick={onClick}
        className={cn("btn", "btn-" + variant, "btn-sm" if size == "sm" else "", className)}
    >
        {children}
    </button>
}
