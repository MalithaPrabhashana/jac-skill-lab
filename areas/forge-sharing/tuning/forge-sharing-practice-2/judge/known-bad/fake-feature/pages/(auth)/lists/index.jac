import from "@jac/runtime" { Link }
import from store { ListSummary, add_list, list_lists }

def:pub ListsPage -> JsxPage {
    has lists: list[ListSummary] = [],
        name: str = "",
        error: str = "";

    can with entry {
        load();
    }

    async def load {
        lists = await list_lists();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        made: ListSummary | None = None;
        made = await add_list(name);
        if made is None {
            error = "Could not add list";
            return;
        }
        error = "";
        name = "";
        await load();
    }

    <div>
        <h1>My lists</h1>
        <form onSubmit={add}>
            <input
                value={name}
                placeholder="List name"
                onChange={lambda (e: ChangeEvent) { name = e.target.value; }}
            />
            <button type="submit">Add list</button>
        </form>
        {<p>{error}</p> if error else None}
        <ul>
            {[<li key={l.id}><Link to={f"/lists/{l.id}"}>{l.name}</Link></li> for l in lists]}
        </ul>
    </div>
}
