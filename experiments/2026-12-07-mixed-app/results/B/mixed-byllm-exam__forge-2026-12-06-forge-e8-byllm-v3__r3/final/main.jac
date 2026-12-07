import from store { Message, add_message, list_messages, share_message, remove_message }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
