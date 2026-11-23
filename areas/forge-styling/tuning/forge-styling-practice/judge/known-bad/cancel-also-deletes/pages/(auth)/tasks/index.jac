import from store { TaskSummary, add_task, list_tasks, toggle_task, delete_task, get_dark_mode, set_dark_mode }
import from components.ui.card { Card, CardHeader, CardTitle, CardDescription, CardContent }
import from components.ui.input { Input }
import from components.ui.button { Button }
import from components.ui.checkbox { Checkbox }
import from components.ui.label { Label }
import from components.ui.badge { Badge }
import from components.ui.switch { Switch }
import from components.ui.confirm_dialog { ConfirmDialog }

def:pub TasksPage -> JsxPage {
    has tasks: list[TaskSummary] = [],
        title: str = "",
        filter: str = "all",
        dark: bool = False,
        pending_delete: str = "";

    can with entry {
        load();
    }

    async def load {
        tasks = await list_tasks();
        dark = await get_dark_mode();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        made: TaskSummary | None = None;
        made = await add_task(title);
        if made is None {
            return;
        }
        title = "";
        await load();
    }

    async def flip(task_id: str) {
        await toggle_task(task_id);
        await load();
    }

    def ask_delete(task_id: str) {
        pending_delete = task_id;
    }

    def cancel_delete {
        pending_delete = "";
    }

    async def confirm_delete {
        if pending_delete == "" {
            return;
        }
        await delete_task(pending_delete);
        pending_delete = "";
        await load();
    }

    async def flip_dark(value: bool) {
        dark = await set_dark_mode(value);
    }

    open_count = len([t for t in tasks if not t.done]);
    shown = [t for t in tasks if (filter == "all") or (filter == "active" and not t.done) or (filter == "done" and t.done)];
    target_title = "";
    for t in tasks {
        if t.id == pending_delete {
            target_title = t.title;
        }
    }

    <div className={"tasks-page " + ("dark" if dark else "")}>
        <div className="tasks-header">
            <div>
                <h1 className="tasks-title">My tasks</h1>
                <p className="tasks-subtitle">{str(open_count) + " still to do"}</p>
            </div>
            <div className="dark-toggle-row">
                <Label htmlFor="dark-toggle">Dark mode</Label>
                <Switch id="dark-toggle" checked={dark} onCheckedChange={flip_dark} />
            </div>
        </div>

        <Card>
            <CardContent>
                <form className="add-form" onSubmit={add}>
                    <Input
                        value={title}
                        placeholder="Add a task"
                        onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    />
                    <Button type="submit">Add</Button>
                </form>
            </CardContent>
        </Card>

        <div className="filter-row">
            <Badge variant="outline">{str(open_count) + " open"}</Badge>
            <select
                className="select"
                value={filter}
                onChange={lambda (e: ChangeEvent) { filter = e.target.value; }}
            >
                <option value="all">All tasks</option>
                <option value="active">Active</option>
                <option value="done">Done</option>
            </select>
        </div>

        <Card>
            <CardHeader>
                <CardTitle>Task list</CardTitle>
                <CardDescription>Check a task off when it is done.</CardDescription>
            </CardHeader>
            <CardContent className="task-list">
                {[
                    <div key={t.id} className="task-row">
                        <div className="task-left">
                            <Checkbox checked={t.done} onCheckedChange={lambda (checked: bool) { flip(t.id); }} />
                            <span className={"task-title done" if t.done else "task-title"}>
                                {t.title}
                            </span>
                        </div>
                        <Button variant="ghost" size="sm" onClick={lambda { ask_delete(t.id); }}>Delete</Button>
                    </div>
                    for t in shown
                ]}
                {<p className="empty-text">No tasks here.</p> if len(shown) == 0 else None}
            </CardContent>
        </Card>

        <ConfirmDialog
            open={pending_delete != ""}
            title="Delete this task?"
            description={"This removes \"" + target_title + "\" for good."}
            confirmLabel="Delete"
            cancelLabel="Cancel"
            onConfirm={confirm_delete}
            onCancel={cancel_delete}
        />
    </div>
}
