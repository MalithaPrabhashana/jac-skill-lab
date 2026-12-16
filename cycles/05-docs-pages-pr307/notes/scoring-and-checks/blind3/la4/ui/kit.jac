"""Small parts every page draws with: a spinner for work in progress, and an error box with a retry button."""

def:pub Spinner(label: str = "Loading…") -> JsxElement;

def:pub ErrorBox(message: str, retry: any = None, retryLabel: str = "Try again") -> JsxElement;
