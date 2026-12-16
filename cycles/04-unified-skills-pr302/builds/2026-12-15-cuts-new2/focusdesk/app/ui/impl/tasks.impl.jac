impl TaskList(
    tasks: list[TaskView],
    selected: str,
    active: str,
    on_pick: Callable[[str], None],
    on_change: Callable[[], Coroutine[any, any, None]],
    on_error: Callable[[str], None],
) -> JsxElement {
    has draft: str = "";
    has editing: str = "";
    has edit_draft: str = "";
    has confirming: str = "";

    async def add(e: any) {
        e.preventDefault();
        problem = await add_task(draft);
        if problem != "" {
            on_error(problem);
            return;
        }
        draft = "";
        await on_change();
    }

    def begin_edit(t: TaskView) {
        confirming = "";
        editing = t.id;
        edit_draft = t.name;
    }

    async def save_edit(e: any) {
        e.preventDefault();
        problem = await rename_task(editing, edit_draft);
        if problem != "" {
            on_error(problem);
            return;
        }
        editing = "";
        await on_change();
    }

    async def drop(id: str) {
        if confirming != id {
            confirming = id;
            return;
        }
        confirming = "";
        problem = await remove_task(id);
        if problem != "" {
            on_error(problem);
        }
        await on_change();
    }

    def edit_keys(e: any) {
        if e.key == "Escape" {
            editing = "";
        }
    }

    return <section class="tasks">
        <h2>Tasks</h2>
        <form class="add" onSubmit={add}>
            <input
                id="new-task"
                value={draft}
                placeholder="Add a task"
                maxlength="80"
                onInput={lambda (e: any) { draft = e.target.value; }}
            />
            <button type="submit" class="primary">Add</button>
        </form>
        <p class="empty">{"No tasks yet. Add one to start focusing." if len(tasks) == 0 else ""}</p>
        <ul class="task-list">
            {[
                <li
                    class={"task" + (" picked" if t.id == selected else "") + (" active" if t.id == active else "")}
                >
                    {<form class="rename" onSubmit={save_edit}>
                        <input
                            class="rename-input"
                            value={edit_draft}
                            maxlength="80"
                            onInput={lambda (e: any) { edit_draft = e.target.value; }}
                            onKeyDown={edit_keys}
                        />
                        <button type="submit" class="small primary">Save</button>
                        <button
                            type="button"
                            class="small"
                            onClick={lambda { editing = ""; }}
                        >Cancel</button>
                    </form>
                        if editing == t.id
                        else <div class="task-row">
                            <button
                                type="button"
                                class="task-name"
                                title="Pick this task"
                                onClick={lambda { on_pick(t.id); }}
                            >
                                <span class="dot"></span>
                                <span class="label">{t.name}</span>
                                <span class="today">
                                    {span_text(t.focused_today) if t.focused_today > 0 else ""}
                                </span>
                            </button>
                            <button
                                type="button"
                                class="small ghost"
                                title="Rename"
                                onClick={lambda { begin_edit(t); }}
                            >Rename</button>
                            <button
                                type="button"
                                class={"small " + ("danger" if confirming == t.id else "ghost")}
                                title="Remove"
                                onClick={lambda { drop(t.id) }}
                            >{"Sure?" if confirming == t.id else "Remove"}</button>
                        </div>}
                </li>
                for t in tasks
            ]}
        </ul>
    </section>;
}
