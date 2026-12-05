import from "@jac/runtime" { Link, useParams }
import from store { RecipeView, get_recipe, update_recipe, share_recipe, unshare_recipe }

def:pub RecipePage -> JsxPage {
    has found: bool = False,
        mine: bool = False,
        owner: str = "",
        title: str = "",
        ingredients: str = "",
        instructions: str = "",
        sharedWith: list[str] = [],
        shareUsername: str = "",
        error: str = "";

    params = useParams();
    recipe_id: str = params["id"];

    can with [recipe_id] entry {
        error = "";
        load();
    }

    async def load {
        view: RecipeView | None = None;
        view = await get_recipe(recipe_id);
        if view is None {
            found = False;
            return;
        }
        found = True;
        mine = view.mine;
        owner = view.owner;
        title = view.title;
        ingredients = view.ingredients;
        instructions = view.instructions;
        sharedWith = view.shared_with;
    }

    async def save(e: FormEvent) {
        e.preventDefault();
        ok: bool = False;
        ok = await update_recipe(recipe_id, title, ingredients, instructions);
        if not ok {
            error = "Could not save";
            return;
        }
        error = "";
        await load();
    }

    async def share(e: FormEvent) {
        e.preventDefault();
        ok: bool = False;
        ok = await share_recipe(recipe_id, shareUsername);
        if not ok {
            error = "No such user";
            return;
        }
        error = "";
        shareUsername = "";
        await load();
    }

    async def unshare(username: str) {
        await unshare_recipe(recipe_id, username);
        await load();
    }

    <div>
        <Link to="/recipes">My recipes</Link>
        {<p>Recipe not found or you don't have access.</p> if not found else None}
        {<h1>{title}</h1> if found else None}
        {<p>{"Shared by " + owner}</p> if (found and not mine) else None}
        {<div>
            <h2>Ingredients</h2>
            <p>{ingredients}</p>
            <h2>Instructions</h2>
            <p>{instructions}</p>
        </div> if (found and not mine) else None}
        {<div>
            <form onSubmit={save}>
                <textarea
                    value={title}
                    placeholder="Title"
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                />
                <textarea
                    value={ingredients}
                    placeholder="Ingredients"
                    onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                />
                <textarea
                    value={instructions}
                    placeholder="Instructions"
                    onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                />
                <button type="submit">Save changes</button>
            </form>
            <h2>Shared with</h2>
            <ul>
                {[
                    <li key={u}>
                        {u}
                        <button onClick={lambda { unshare(u); }}>Unshare</button>
                    </li>
                    for u in sharedWith
                ]}
            </ul>
            <form onSubmit={share}>
                <input
                    value={shareUsername}
                    placeholder="Username to share with"
                    onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                />
                <button type="submit">Share</button>
            </form>
        </div> if (found and mine) else None}
        {<p>{error}</p> if error else None}
    </div>
}
