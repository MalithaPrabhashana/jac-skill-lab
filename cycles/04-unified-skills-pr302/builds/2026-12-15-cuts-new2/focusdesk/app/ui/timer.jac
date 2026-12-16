"""The timer face: the time left in a focus session or a break, its progress ring, and its controls."""

def TimerPanel(
    timer: TimerView,
    remaining: float,
    settings: SettingsView,
    picked_name: str,
    on_start: Callable[[], Coroutine[any, any, None]],
    on_pause: Callable[[], Coroutine[any, any, None]],
    on_resume: Callable[[], Coroutine[any, any, None]],
    on_stop: Callable[[], Coroutine[any, any, None]],
) -> JsxElement;
