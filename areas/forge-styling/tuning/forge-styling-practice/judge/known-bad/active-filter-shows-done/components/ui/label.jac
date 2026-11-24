import from ...lib.utils { cn }

def:pub Label(children: any = None, htmlFor: str = "", className: str = "") -> JsxElement {
    <label htmlFor={htmlFor} className={cn("label", className)}>{children}</label>
}
