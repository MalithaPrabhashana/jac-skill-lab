import from store { add_message, list_my_messages, get_message, handoff_message, Message }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
