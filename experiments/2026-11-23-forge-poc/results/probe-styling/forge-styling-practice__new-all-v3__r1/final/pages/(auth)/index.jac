import from store { Task, add_task, list_tasks, toggle_task, delete_task, ListIncomplete }

def:pub TasksPage -> JsxPage {
    has tasks: list[Task] = [],
        newTaskTitle: str = "",
        error: str = "",
        showIncomplete: bool = True,
        taskToDelete: str | None = None;

    can with entry { load(); }

    async def load {
        tasks = await list_tasks();
    }

    async def add_task_handler(e: FormEvent) {
        e.preventDefault();
        error = "";
        result: Task | None = None;
        result = await add_task(newTaskTitle);
        if result is None {
            error = "Task title cannot be empty";
            return;
        }
        newTaskTitle = "";
        await load();
    }

    async def toggle_handler(task_id: str) {
        await toggle_task(task_id);
        await load();
    }

    async def delete_handler(task_id: str) {
        taskToDelete = task_id;
    }

    async def confirm_delete {
        if taskToDelete is not None {
            await delete_task(taskToDelete);
            taskToDelete = None;
            await load();
        }
    }

    def cancel_delete {
        taskToDelete = None;
    }

    display_tasks = tasks;
    if showIncomplete {
        display_tasks = [t for t in tasks if not t.completed];
    }

    <div>
        <h1>My Tasks</h1>

        <form onSubmit={add_task_handler}>
            <input
                placeholder="Add a new task..."
                value={newTaskTitle}
                onChange={lambda (e: ChangeEvent) { newTaskTitle = e.target.value; }}
                autoFocus={True}
            />
            <button type="submit">Add Task</button>
        </form>

        {error and <p class="error">{error}</p>}

        <div class="filter-buttons">
            <button
                onClick={lambda { showIncomplete = False; }}
                class={"active" if not showIncomplete else ""}
            >
                All ({len(tasks)})
            </button>
            <button
                onClick={lambda { showIncomplete = True; }}
                class={"active" if showIncomplete else ""}
            >
                To Do ({len([t for t in tasks if not t.completed])})
            </button>
        </div>

        {len(display_tasks) == 0 and <div class="empty-state">
            {(showIncomplete and "All done! 🎉") or "No tasks yet"}
        </div>}

        {len(display_tasks) > 0 and <ul class="task-list">
            {[
                <li key={jid(t)} class={("task-item completed" if t.completed else "task-item")}>
                    <label>
                        <input
                            type="checkbox"
                            checked={t.completed}
                            onChange={lambda { toggle_handler(jid(t)); }}
                        />
                        {t.title}
                    </label>
                    <button class="danger" onClick={lambda { delete_handler(jid(t)); }}>Delete</button>
                </li>
                for t in display_tasks
            ]}
        </ul>}

        {taskToDelete is not None and <div class="modal-overlay">
            <div class="modal-content">
                <p>Delete this task? This action cannot be undone.</p>
                <div class="modal-buttons">
                    <button class="danger" onClick={lambda { confirm_delete(); }}>Delete</button>
                    <button onClick={lambda { cancel_delete(); }}>Cancel</button>
                </div>
            </div>
        </div>}
    </div>
}
