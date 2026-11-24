import from "@jac/runtime" { useLocation }
import from store { Task, add_task, list_tasks, update_task, remove_task, ListOpenTasks }

def:pub TasksPage -> JsxPage {
    has tasks: list[Task] = [],
        openCount: int = 0,
        newTaskTitle: str = "",
        error: str = "",
        showOnlyOpen: bool = True,
        taskToDelete: str | None = None,
        darkMode: bool = False;

    loc = useLocation();

    can with [loc.pathname] entry {
        load();
        if localStorage.getItem("darkMode") {
            darkMode = localStorage.getItem("darkMode") == "true";
        }
    }

    async def load {
        tasks = await list_tasks();
        res = root spawn ListOpenTasks();
        openCount = len(res.reports);
    }

    async def addTask(e: FormEvent) {
        e.preventDefault();
        made: Task | None = None;
        made = await add_task(newTaskTitle);
        if made is None {
            error = "Task not added";
            return;
        }
        error = "";
        newTaskTitle = "";
        await load();
    }

    async def toggleTaskDone(taskId: str, done: bool) {
        await update_task(taskId, not done);
        await load();
    }

    async def confirmDelete(taskId: str) {
        taskToDelete = taskId;
    }

    async def deleteTask {
        if taskToDelete {
            await remove_task(taskToDelete);
            taskToDelete = None;
            await load();
        }
    }

    async def cancelDelete {
        taskToDelete = None;
    }

    visibleTasks: list[Task] = [t for t in tasks if not (showOnlyOpen and t.done)];

    bgColor: str = "#1a1a1a" if darkMode else "#ffffff";
    textColor: str = "#ffffff" if darkMode else "#000000";
    inputBgColor: str = "#333" if darkMode else "#fff";
    inputTextColor: str = "#fff" if darkMode else "#000";
    borderColor: str = "#444" if darkMode else "#eee";
    lightTextColor: str = "#aaa" if darkMode else "#666";
    dimTextColor: str = "#888" if darkMode else "#999";
    strikethroughColor: str = "#888" if darkMode else "#999";
    modalBgColor: str = "#2a2a2a" if darkMode else "#ffffff";
    buttonBgColor: str = "#444" if darkMode else "#eee";
    buttonTextColor: str = "#fff" if darkMode else "#000";
    errorColor: str = "#d32f2f";
    lightDimColor: str = "#ccc" if darkMode else "#666";

    <div style={{"backgroundColor": bgColor, "color": textColor, "minHeight": "100vh", "fontFamily": "system-ui, sans-serif"}}>
        <div style={{"maxWidth": "600px", "margin": "0 auto", "padding": "2rem"}}>
            <h1 style={{"marginBottom": "2rem"}}>My Tasks</h1>

            <form onSubmit={addTask} style={{"display": "flex", "gap": "0.5rem", "marginBottom": "2rem"}}>
                <input placeholder="Add a new task..." value={newTaskTitle}
                    onChange={lambda (e: ChangeEvent) { newTaskTitle = e.target.value; }}
                    style={{"flex": "1", "padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "fontSize": "1rem", "backgroundColor": inputBgColor, "color": inputTextColor}}/>
                <button type="submit" style={{"padding": "0.75rem 1.5rem", "backgroundColor": "#1976d2", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    Add
                </button>
            </form>

            {<p style={{"color": errorColor, "marginBottom": "1rem"}}>{error}</p> if error else <></>}

            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "marginBottom": "1rem"}}>
                <span style={{"fontSize": "0.95rem", "color": lightTextColor}}>
                    {openCount} task{openCount != 1 and "s" or ""} left
                </span>
                <label style={{"display": "flex", "alignItems": "center", "gap": "0.5rem", "cursor": "pointer"}}>
                    <input type="checkbox" checked={showOnlyOpen}
                        onChange={lambda (e: ChangeEvent) { showOnlyOpen = e.target.checked; }}
                        style={{"cursor": "pointer"}}/>
                    Show only incomplete
                </label>
            </div>

            <ul style={{"listStyle": "none", "padding": "0", "margin": "0"}}>
                {[
                    <li key={jid(t)} style={{"display": "flex", "alignItems": "center", "padding": "1rem", "borderBottom": f"1px solid {borderColor}", "gap": "1rem"}}>
                        <input type="checkbox" checked={t.done}
                            onChange={lambda { toggleTaskDone(jid(t), t.done); }}
                            style={{"cursor": "pointer", "width": "20px", "height": "20px"}}/>
                        <span style={{"flex": "1", "textDecoration": t.done and "line-through" or "none", "color": t.done and strikethroughColor or textColor}}>
                            {t.title}
                        </span>
                        <button onClick={lambda { confirmDelete(jid(t)); }}
                            style={{"padding": "0.5rem 1rem", "backgroundColor": errorColor, "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                            Delete
                        </button>
                    </li>
                    for t in visibleTasks
                ]}
            </ul>

            {<p style={{"textAlign": "center", "color": dimTextColor, "marginTop": "2rem"}}>
                {showOnlyOpen and len(tasks) > 0 and "All tasks done! 🎉" or "No tasks yet. Add one to get started!"}
            </p> if len(visibleTasks) == 0 else <></>}
        </div>

        {<div style={{"position": "fixed", "top": "0", "left": "0", "right": "0", "bottom": "0", "backgroundColor": "rgba(0, 0, 0, 0.5)", "display": "flex", "justifyContent": "center", "alignItems": "center", "zIndex": "1000"}}>
            <div style={{"backgroundColor": modalBgColor, "padding": "2rem", "borderRadius": "8px", "boxShadow": "0 4px 20px rgba(0, 0, 0, 0.3)", "maxWidth": "400px"}}>
                <h2 style={{"marginTop": "0", "marginBottom": "1rem"}}>Delete Task?</h2>
                <p style={{"marginBottom": "2rem", "color": lightDimColor}}>Are you sure you want to delete this task? This can't be undone.</p>
                <div style={{"display": "flex", "gap": "1rem", "justifyContent": "flex-end"}}>
                    <button onClick={lambda { cancelDelete(); }}
                        style={{"padding": "0.75rem 1.5rem", "backgroundColor": buttonBgColor, "color": buttonTextColor, "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                        Cancel
                    </button>
                    <button onClick={lambda { deleteTask(); }}
                        style={{"padding": "0.75rem 1.5rem", "backgroundColor": errorColor, "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                        Delete
                    </button>
                </div>
            </div>
        </div> if taskToDelete else <></>}
    </div>
}
