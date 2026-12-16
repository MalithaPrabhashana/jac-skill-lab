"""Light and dark mode: the theme a student chose, or their system's, kept in the browser."""

def load_theme -> str;

def apply_theme(theme: str);

def:pub ThemeToggle -> JsxElement;
