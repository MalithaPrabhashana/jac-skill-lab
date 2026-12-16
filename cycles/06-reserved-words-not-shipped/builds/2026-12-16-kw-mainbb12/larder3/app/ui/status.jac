"""Small pieces every page shows its state with: a spinner while waiting, and an error with a way to try again."""

def:pub Loading(text: str = "Loading…") -> JsxElement;

def:pub ErrorBox(message: str, onRetry: any = None) -> JsxElement | None;

def:pub Done(message: str) -> JsxElement | None;
