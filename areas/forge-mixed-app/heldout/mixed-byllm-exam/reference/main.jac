import from store {
    Message, MessageCard, MessageView,
    ensure_profile, add_message, list_messages, get_message, get_shared_message,
    share_message, shared_with_me
}

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
