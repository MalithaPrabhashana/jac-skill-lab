import from store { Reminder, ReminderView, add_reminder, list_reminders, delete_reminder }

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
