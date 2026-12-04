import from "@jac/runtime" { Link, useParams }
import from store { ListView, get_list, add_item, set_item_done, share_list }

def:pub ListPage -> JsxPage {
    has list_data: ListView | None = None,
        item_text: str = "",
        share_username: str = "",
        share_message: str = "";

    params = useParams();
    list_id: str = params["id"];

    can with [list_id] entry {
        share_message = "";
        load();
    }

    async def load {
        list_data = await get_list(list_id);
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

    async def do_share(e: FormEvent) {
        e.preventDefault();
        ok: bool = False;
        ok = await share_list(list_id, share_username);
        if ok {
            share_message = f"Shared with {share_username}";
            share_username = "";
        } else {
            share_message = "Could not share - check the username";
        }
    }

    <div>
        <Link to="/lists">All lists</Link>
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
        <h2>Share this list</h2>
        <form onSubmit={do_share}>
            <input
                value={share_username}
                placeholder="Username to share with"
                onChange={lambda (e: ChangeEvent) { share_username = e.target.value; }}
            />
            <button type="submit">Share</button>
        </form>
        {<p>{share_message}</p> if share_message else None}
    </div>
}
