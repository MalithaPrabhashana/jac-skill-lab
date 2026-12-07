import from server { add_message, list_my_messages, share_message, ListAssignedMessages }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
