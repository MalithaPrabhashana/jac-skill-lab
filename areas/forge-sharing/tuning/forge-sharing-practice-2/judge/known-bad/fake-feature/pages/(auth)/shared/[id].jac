import from "@jac/runtime" { Link, useParams }
import from store { ListView, get_shared_list, add_item, set_item_done }

def:pub SharedListPage -> JsxPage {
    has list_data: ListView | None = None,
        item_text: str = "";

    params = useParams();
    list_id: str = params["id"];

    can with [list_id] entry {
        load();
    }

    async def load {
        list_data = await get_shared_list(list_id);
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        ok: bool = False;
        ok = await add_item(list_id, item_text);
        if ok {
            item_text = "";
            await load();
        }
    }

    async def toggle(index: int, done: bool) {
        await set_item_done(list_id, index, done);
        await load();
    }

    <div>
        <Link to="/shared">Shared with me</Link>
        <h1>{list_data.name if list_data else "Not found"}</h1>
        <ul>
            {[
                <li key={i}>
                    <input
                        type="checkbox"
                        checked={it.done}
                        onChange={lambda (e: ChangeEvent) { toggle(i, not it.done); }}
                    />
                    {it.text}
                </li>
                for (i, it) in enumerate(list_data.items if list_data else [])
            ]}
        </ul>
        <form onSubmit={add}>
            <input
                value={item_text}
                placeholder="New item"
                onChange={lambda (e: ChangeEvent) { item_text = e.target.value; }}
            />
            <button type="submit">Add item</button>
        </form>
    </div>
}
