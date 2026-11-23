import from ...lib.utils { cn }

def:pub Badge(children: any = None, variant: str = "default", className: str = "") -> JsxElement {
    <span className={cn("badge", "badge-" + variant, className)}>{children}</span>
}
