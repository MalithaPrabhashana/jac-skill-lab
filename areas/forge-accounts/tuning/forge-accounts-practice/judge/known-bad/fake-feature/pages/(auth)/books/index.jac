import from store { BookSummary }

def:pub BooksPage -> JsxPage {
    has books: list[BookSummary] = [],
        title: str = "",
        author: str = "",
        error: str = "",
        next_id: int = 0;

    def add(e: FormEvent) {
        e.preventDefault();
        clean = title.strip();
        if clean == "" {
            error = "Could not add book";
            return;
        }
        next_id = next_id + 1;
        books = books + [BookSummary(id=str(next_id), title=clean, author=author.strip())];
        error = "";
        title = "";
        author = "";
    }

    <div>
        <h1>My reading list</h1>
        <form onSubmit={add}>
            <input
                value={title}
                placeholder="Title"
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
            />
            <input
                value={author}
                placeholder="Author"
                onChange={lambda (e: ChangeEvent) { author = e.target.value; }}
            />
            <button type="submit">Add book</button>
        </form>
        {<p>{error}</p> if error else None}
        <ul>
            {[<li key={b.id}>{b.title} - {b.author}</li> for b in books]}
        </ul>
        {<p>No books yet.</p> if not books else None}
    </div>
}
