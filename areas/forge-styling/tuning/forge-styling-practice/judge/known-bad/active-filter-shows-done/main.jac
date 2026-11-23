import "./styles/global.css";
import from store {
    Task, TaskSummary, add_task, list_tasks, toggle_task, delete_task, get_dark_mode, set_dark_mode
}

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
