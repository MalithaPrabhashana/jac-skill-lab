import from store { Message, add_message, list_messages, remove_message, share_message }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
