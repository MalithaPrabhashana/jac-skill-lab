import from store {
    BookSummary, add_book, list_books
}

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
