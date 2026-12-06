import from store {
    MessageCard, MessageView, add_message, list_messages, get_message
}

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
