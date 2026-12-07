import from store { Message, add_message, list_messages, get_message, remove_message, share_message }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
