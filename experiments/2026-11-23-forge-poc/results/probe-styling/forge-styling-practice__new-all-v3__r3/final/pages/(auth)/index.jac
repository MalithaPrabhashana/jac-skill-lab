import from "@jac/runtime" { useLocation }
import from store { Task, add_task, list_tasks, toggle_task, remove_task, TaskStats }

def:pub TasksPage -> JsxPage {
    has tasks: list[Task] = [],
        taskTitle: str = "",
        error: str = "",
        showOnlyIncomplete: bool = False,
        taskToDelete: str | None = None,
        darkMode: bool = False,
        stats: dict[str, int] = {"total": 0, "done": 0};

    loc = useLocation();

    can with [loc.pathname] entry { load_tasks(); }

    async def load_tasks {
        tasks = await list_tasks();
        res = root spawn TaskStats();
        stats = {
            "total": res.total,
            "done": res.done,
            "remaining": res.total - res.done
        };
        saved: str | None = None;
        saved = localStorage.getItem("darkMode");
        if saved { darkMode = saved == "true"; }
    }

    async def add_new_task {
        if not taskTitle.strip() {
            error = "Task cannot be empty";
            return;
        }
        made: Task | None = None;
        made = await add_task(taskTitle);
        if made is None {
            error = "Failed to add task";
            return;
        }
        taskTitle = "";
        error = "";
        await load_tasks();
    }

    async def toggle_done(task_id: str) {
        await toggle_task(task_id);
        await load_tasks();
    }

    async def confirm_delete(task_id: str) {
        taskToDelete = task_id;
    }

    async def delete_task {
        if taskToDelete {
            await remove_task(taskToDelete);
            taskToDelete = None;
            await load_tasks();
        }
    }

    def cancel_delete {
        taskToDelete = None;
    }

    def get_filtered_tasks -> list[Task] {
        if showOnlyIncomplete {
            return [t for t in tasks if not t.done];
        }
        return tasks;
    }

    filtered: list[Task] = get_filtered_tasks();
    bgColor: str = "#1a1a1a" if darkMode else "#ffffff";
    textColor: str = "#ffffff" if darkMode else "#000000";
    cardBg: str = "#2a2a2a" if darkMode else "#f9f9f9";
    cardBorder: str = "#444" if darkMode else "#eee";
    inputBg: str = "#2a2a2a" if darkMode else "#fff";
    inputBorder: str = "#444" if darkMode else "#ddd";
    strikeColor: str = "#888" if darkMode else "#999";
    errorBg: str = "#3a2a2a" if darkMode else "#fee";
    errorBorder: str = "#8b4444" if darkMode else "#fcc";
    errorColor: str = "#ffaaaa" if darkMode else "#c33";
    labelColor: str = "#aaa" if darkMode else "#999";

    <div style={{"padding": "2rem", "background": bgColor, "color": textColor, "minHeight": "100vh"}}>
        <div style={{"maxWidth": "600px", "margin": "0 auto"}}>
            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "marginBottom": "2rem"}}>
                <h1 style={{"margin": "0"}}>My Tasks</h1>
                <div style={{"textAlign": "right", "fontSize": "0.9rem", "color": labelColor}}>
                    <div>{stats["done"]}/{stats["total"]} completed</div>
                    <div>{stats["remaining"]} remaining</div>
                </div>
            </div>

            <form onSubmit={lambda (e: FormEvent) { e.preventDefault(); add_new_task(); }} style={{"marginBottom": "2rem"}}>
                <div style={{"display": "flex", "gap": "0.5rem"}}>
                    <input
                        type="text"
                        placeholder="Add a new task..."
                        value={taskTitle}
                        onChange={lambda (e: ChangeEvent) { taskTitle = e.target.value; }}
                        style={{"flex": "1", "padding": "0.75rem", "border": "1px solid " + inputBorder, "borderRadius": "4px", "background": inputBg, "color": textColor, "fontSize": "1rem"}}
                    />
                    <button
                        type="submit"
                        style={{"padding": "0.75rem 1.5rem", "background": "#667eea", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}
                    >
                        Add
                    </button>
                </div>
            </form>

            {error and <div style={{"background": errorBg, "border": "1px solid " + errorBorder, "color": errorColor, "padding": "0.75rem", "borderRadius": "4px", "marginBottom": "1rem"}}>
                {error}
            </div>}

            <div style={{"marginBottom": "1.5rem"}}>
                <label style={{"display": "flex", "alignItems": "center", "gap": "0.5rem", "cursor": "pointer"}}>
                    <input
                        type="checkbox"
                        checked={showOnlyIncomplete}
                        onChange={lambda (e: ChangeEvent) { showOnlyIncomplete = e.target.checked; }}
                    />
                    <span>Show only incomplete tasks</span>
                </label>
            </div>

            {len(filtered) == 0 and <p style={{"textAlign": "center", "color": labelColor, "padding": "2rem"}}>
                {"All tasks completed! 🎉" if showOnlyIncomplete else "No tasks yet. Add one above!"}
            </p>}

            <ul style={{"listStyle": "none", "padding": "0", "margin": "0"}}>
                {[
                    <li key={jid(task)} style={{"display": "flex", "alignItems": "center", "gap": "0.75rem", "padding": "1rem", "background": cardBg, "border": "1px solid " + cardBorder, "borderRadius": "4px", "marginBottom": "0.75rem", "transition": "all 0.2s"}}>
                        <input
                            type="checkbox"
                            checked={task.done}
                            onChange={lambda { toggle_done(jid(task)); }}
                            style={{"cursor": "pointer", "width": "20px", "height": "20px"}}
                        />
                        <span style={{"flex": "1", "textDecoration": "line-through" if task.done else "none", "color": strikeColor if task.done else textColor, "wordBreak": "break-word"}}>
                            {task.title}
                        </span>
                        <button
                            onClick={lambda { confirm_delete(jid(task)); }}
                            style={{"padding": "0.5rem 0.75rem", "background": "#e74c3c", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "0.9rem"}}
                        >
                            Delete
                        </button>
                    </li>
                    for task in filtered
                ]}
            </ul>
        </div>

        {taskToDelete and <div style={{"position": "fixed", "top": "0", "left": "0", "right": "0", "bottom": "0", "background": "rgba(0,0,0,0.5)", "display": "flex", "justifyContent": "center", "alignItems": "center", "zIndex": "1000"}}>
            <div style={{"background": cardBg, "padding": "2rem", "borderRadius": "8px", "boxShadow": "0 10px 25px rgba(0,0,0,0.3)", "maxWidth": "400px"}}>
                <h2 style={{"marginTop": "0", "color": "#e74c3c"}}>Delete Task?</h2>
                <p>Are you sure you want to delete this task? This action cannot be undone.</p>
                <div style={{"display": "flex", "gap": "1rem"}}>
                    <button
                        onClick={lambda { delete_task(); }}
                        style={{"flex": "1", "padding": "0.75rem", "background": "#e74c3c", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}
                    >
                        Delete
                    </button>
                    <button
                        onClick={lambda { cancel_delete(); }}
                        style={{"flex": "1", "padding": "0.75rem", "background": inputBorder, "color": textColor, "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}
                    >
                        Cancel
                    </button>
                </div>
            </div>
        </div>}
    </div>
}
