import from store {
    Message, add_message, list_messages, remove_message,
    share_message, list_shared_messages, get_message
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
