import from store { Message, add_message, list_messages, list_assigned_to_me, get_message, assign_message, unassign_message, delete_message }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
