import from store { add_message, get_my_messages, share_message, remove_message }

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
