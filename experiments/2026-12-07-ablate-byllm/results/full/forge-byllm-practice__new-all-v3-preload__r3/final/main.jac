import from store_api { add_summary, list_summaries, remove_summary }

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
