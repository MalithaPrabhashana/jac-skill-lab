import from store { Task, add_task, list_tasks, toggle_task, remove_task, TaskStats }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
