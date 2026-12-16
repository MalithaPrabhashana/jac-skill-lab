import from "@jac/runtime" { __getLocalStorage, __setLocalStorage }

def saved_theme -> str;

def apply_theme(theme: str);

def:pub ThemeToggle -> JsxElement;
