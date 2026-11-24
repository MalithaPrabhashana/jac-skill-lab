import from books { Book, add_book, list_books, finish_book }

def:pub app -> JsxElement {
    has books: list[Book] = [],
        title: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        books = await list_books();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        made: Book | None = None;
        made = await add_book(title);
        if made is None {
            error = "Not added";
            return;
        }
        error = "";
        title = "";
        await load();
    }

    async def finish(t: str) {
        await finish_book(t);
        await load();
    }

    to_read: int = len([b for b in books if not b.done]);

    <div>
        <form onSubmit={add}>
            <input placeholder="Book title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
            <button type="submit">Add</button>
        </form>
        {error and <p>{error}</p>}
        <p>{to_read} to read</p>
        <ul>
            {[
                <li key={jid(b)}>
                    {b.title}
                    {<span> (done)</span> if b.done else <button onClick={lambda { finish(b.title); }}>Finished</button>}
                </li>
                for b in books
            ]}
        </ul>
    </div>
}
