"""The settings view: how long a focus session and a break last, and whether their end plays a chime."""

def SettingsPanel(
    settings: SettingsView, on_change: Callable[[], Coroutine[any, any, None]]
) -> JsxElement;
