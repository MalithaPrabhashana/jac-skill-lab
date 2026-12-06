import from store { BookSummary, add_book, list_books }

def:pub BooksPage -> JsxPage {
    has books: list[BookSummary] = [],
        title: str = "",
        author: str = "",
        error: str = "";

    can with entry {
        load();
    }

    async def load {
        books = await list_books();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        made: BookSummary | None = None;
        made = await add_book(title, author);
        if made is None {
            error = "Could not add book";
            return;
        }
        error = "";
        title = "";
        author = "";
        await load();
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
