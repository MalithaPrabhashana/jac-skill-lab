"""The task list: adding, picking, renaming and removing the tasks a focus session is for."""

def TaskList(
    tasks: list[TaskView],
    selected: str,
    active: str,
    on_pick: Callable[[str], None],
    on_change: Callable[[], Coroutine[any, any, None]],
    on_error: Callable[[str], None],
) -> JsxElement;
