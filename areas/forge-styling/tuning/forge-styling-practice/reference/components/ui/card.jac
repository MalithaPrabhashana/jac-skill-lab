import from ...lib.utils { cn }

def:pub Card(children: any = None, className: str = "") -> JsxElement {
    <div className={cn("card", className)}>{children}</div>
}

def:pub CardHeader(children: any = None, className: str = "") -> JsxElement {
    <div className={cn("card-header", className)}>{children}</div>
}

def:pub CardTitle(children: any = None, className: str = "") -> JsxElement {
    <h2 className={cn("card-title", className)}>{children}</h2>
}

def:pub CardDescription(children: any = None, className: str = "") -> JsxElement {
    <p className={cn("card-description", className)}>{children}</p>
}

def:pub CardContent(children: any = None, className: str = "") -> JsxElement {
    <div className={cn("card-content", className)}>{children}</div>
}
