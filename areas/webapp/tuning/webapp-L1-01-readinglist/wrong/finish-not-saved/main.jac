import from books { Book, add_book, list_books, finish_book }

def:pub app -> JsxElement {
    has books: list[Book] = [],
        title: str = "",
        message: str = "";

    can with entry {
        load();
    }

    async def load {
        books = await list_books();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        added = await add_book(title);
        if added is None {
            message = "Not added";
        } else {
            message = "";
            title = "";
        }
        await load();
    }

    async def finish(t: str) {
        await finish_book(t);
        await load();
    }

    left = len([b for b in books if not b.done]);
    <div>
        <h1>Reading list</h1>
        <form onSubmit={add}>
            <input
                placeholder="Book title"
                value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
            />
            <button type="submit">Add</button>
        </form>
        {message and <p>{message}</p>}
        <p>{left} to read</p>
        <ul>
            {[
                <li key={b.title}>
                    {b.title}
                    {b.done and " (done)"}
                    {(not b.done) and <button onClick={lambda { finish(b.title); }}>Finished</button>}
                </li>
                for b in books
            ]}
        </ul>
    </div>
}
