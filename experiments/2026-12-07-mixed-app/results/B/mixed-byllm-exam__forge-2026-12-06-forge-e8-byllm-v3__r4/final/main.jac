import from store { Message, SharedMessageRef, add_message, list_my_messages, share_message_with, get_shared_messages_for_user }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
