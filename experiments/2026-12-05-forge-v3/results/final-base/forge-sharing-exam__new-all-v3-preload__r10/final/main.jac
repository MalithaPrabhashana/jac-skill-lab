import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn, useNavigate }
import from store { Recipe, get_recipes, delete_recipe, add_recipe, update_recipe, share_recipe, unshare_recipe }

def:pub app -> JsxElement {
    has loggedIn: bool = jacIsLoggedIn(),
        currentPage: str = "list",
        selectedRecipeId: str = "",
        recipes: list[Recipe] = [],
        selectedRecipe: Recipe | None = None,
        username: str = "demo",
        title: str = "",
        ingredients: str = "",
        instructions: str = "",
        shareUsername: str = "",
        error: str = "",
        success: str = "",
        authUsername: str = "",
        authPassword: str = "",
        isSignup: bool = False,
        showForm: bool = False;

    can with entry { load(); }

    async def load {
        loggedIn = jacIsLoggedIn();
        if loggedIn {
            recipes = await get_recipes(username);
        }
    }

    async def doSignup {
        if not authUsername.strip() or not authPassword.strip() {
            error = "Please fill in all fields";
            return;
        }
        res = await jacSignup(authUsername.strip(), authPassword.strip());
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await doLogin();
    }

    async def doLogin {
        if not authUsername.strip() or not authPassword.strip() {
            error = "Please fill in all fields";
            return;
        }
        ok: bool = False;
        ok = await jacLogin(authUsername.strip(), authPassword.strip());
        if ok {
            username = authUsername.strip();
            authUsername = "";
            authPassword = "";
            error = "";
            isSignup = False;
            await load();
        } else {
            error = "Login failed";
        }
    }

    async def addRecipe {
        if not title.strip() or not ingredients.strip() or not instructions.strip() {
            error = "All fields are required";
            return;
        }
        ing_list: list[str] = [i.strip() for i in ingredients.split("\n") if i.strip()];
        if len(ing_list) == 0 {
            error = "Please add at least one ingredient";
            return;
        }
        result: str = "";
        result = await add_recipe(title.strip(), ing_list, instructions.strip(), username);
        if result {
            title = "";
            ingredients = "";
            instructions = "";
            error = "";
            success = "Recipe added!";
            showForm = False;
            await load();
        } else {
            error = "Failed to add recipe";
        }
    }

    async def remove(recipe_id: str) {
        ok: bool = False;
        ok = await delete_recipe(recipe_id, username);
        if ok {
            success = "Recipe deleted";
            await load();
        }
    }

    async def viewRecipe(recipe_id: str) {
        for r in recipes {
            if jid(r) == recipe_id {
                selectedRecipe = r;
                selectedRecipeId = recipe_id;
                currentPage = "view";
                break;
            }
        }
    }

    async def share {
        if not shareUsername.strip() {
            error = "Please enter a username";
            return;
        }
        ok: bool = False;
        ok = await share_recipe(selectedRecipeId, username, shareUsername.strip());
        if ok {
            shareUsername = "";
            success = "Recipe shared!";
            error = "";
            await load();
        } else {
            error = "Could not share recipe (might already be shared)";
        }
    }

    async def unshare(target: str) {
        ok: bool = False;
        ok = await unshare_recipe(selectedRecipeId, username, target);
        if ok {
            success = "Sharing stopped";
            error = "";
            await load();
        }
    }

    <>
    {not loggedIn and <div style={dict(padding="2rem", maxWidth="400px", margin="2rem auto")}>
        <h1 style={dict(textAlign="center", color="#2c3e50")}>Recipe Box</h1>
        <div style={dict(backgroundColor="white", padding="2rem", borderRadius="8px", boxShadow="0 2px 4px rgba(0,0,0,0.1)")}>
            <h2 style={dict(textAlign="center", color="#2c3e50")}>{"Sign Up" if isSignup else "Log In"}</h2>
            {error and <div style={dict(backgroundColor="#ffe6e6", color="#c00", padding="1rem", borderRadius="4px", marginBottom="1rem")}>{error}</div>}
            <div style={dict(marginBottom="1rem")}>
                <label style={dict(display="block", marginBottom="0.5rem", fontWeight="bold", color="#2c3e50")}>Username</label>
                <input
                    placeholder="Choose a username"
                    value={authUsername}
                    onChange={lambda (e: ChangeEvent) { authUsername = e.target.value; error = ""; }}
                    style={dict(width="100%", padding="0.75rem", border="1px solid #bdc3c7", borderRadius="4px", boxSizing="border-box", fontSize="1rem")}
                />
            </div>
            <div style={dict(marginBottom="1.5rem")}>
                <label style={dict(display="block", marginBottom="0.5rem", fontWeight="bold", color="#2c3e50")}>Password</label>
                <input
                    placeholder="At least 8 characters"
                    type="password"
                    value={authPassword}
                    onChange={lambda (e: ChangeEvent) { authPassword = e.target.value; error = ""; }}
                    style={dict(width="100%", padding="0.75rem", border="1px solid #bdc3c7", borderRadius="4px", boxSizing="border-box", fontSize="1rem")}
                />
            </div>
            <button
                onClick={lambda { if isSignup { doSignup(); } else { doLogin(); } }}
                style={dict(width="100%", padding="0.75rem", backgroundColor="#27ae60", color="white", border="none", borderRadius="4px", fontSize="1rem", fontWeight="bold", cursor="pointer", marginBottom="1rem")}
            >
                {"Sign Up" if isSignup else "Log In"}
            </button>
            <button
                onClick={lambda { isSignup = not isSignup; error = ""; }}
                style={dict(width="100%", padding="0.75rem", backgroundColor="#f39c12", color="white", border="none", borderRadius="4px", fontSize="1rem", fontWeight="bold", cursor="pointer")}
            >
                {"Already have an account?" if isSignup else "Need an account?"}
            </button>
        </div>
    </div>}

    {loggedIn and currentPage == "list" and <div style={dict(padding="2rem", maxWidth="1200px", margin="0 auto")}>
        <div style={dict(display="flex", justifyContent="space-between", alignItems="center", marginBottom="2rem")}>
            <h1 style={dict(color="#2c3e50", margin="0")}>My Recipes</h1>
            <div>
                <button
                    onClick={lambda { showForm = not showForm; error = ""; success = ""; }}
                    style={dict(padding="0.75rem 1.5rem", backgroundColor="#3498db", color="white", border="none", borderRadius="4px", cursor="pointer", fontSize="1rem", fontWeight="bold", marginRight="1rem")}
                >
                    {"Cancel" if showForm else "➕ New Recipe"}
                </button>
                <button
                    onClick={lambda { jacLogout(); loggedIn = False; }}
                    style={dict(padding="0.75rem 1.5rem", backgroundColor="#e74c3c", color="white", border="none", borderRadius="4px", cursor="pointer", fontSize="1rem", fontWeight="bold")}
                >
                    Log out
                </button>
            </div>
        </div>

        {showForm and <div style={dict(backgroundColor="white", padding="2rem", borderRadius="8px", marginBottom="2rem", boxShadow="0 2px 4px rgba(0,0,0,0.1)")}>
            <h2 style={dict(marginTop="0", color="#2c3e50")}>Add New Recipe</h2>
            {error and <div style={dict(backgroundColor="#ffe6e6", color="#c00", padding="1rem", borderRadius="4px", marginBottom="1rem")}>{error}</div>}
            <div style={dict(marginBottom="1rem")}>
                <label style={dict(display="block", marginBottom="0.5rem", fontWeight="bold", color="#2c3e50")}>Recipe Title</label>
                <input
                    placeholder="e.g., Chocolate Chip Cookies"
                    value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    style={dict(width="100%", padding="0.75rem", border="1px solid #bdc3c7", borderRadius="4px", boxSizing="border-box", fontSize="1rem")}
                />
            </div>
            <div style={dict(marginBottom="1rem")}>
                <label style={dict(display="block", marginBottom="0.5rem", fontWeight="bold", color="#2c3e50")}>Ingredients (one per line)</label>
                <textarea
                    placeholder="2 cups flour\n1 cup sugar\n..."
                    value={ingredients}
                    onChange={lambda (e: ChangeEvent) { ingredients = e.target.value; }}
                    style={dict(width="100%", padding="0.75rem", border="1px solid #bdc3c7", borderRadius="4px", boxSizing="border-box", fontSize="1rem", minHeight="120px", fontFamily="monospace")}
                />
            </div>
            <div style={dict(marginBottom="1.5rem")}>
                <label style={dict(display="block", marginBottom="0.5rem", fontWeight="bold", color="#2c3e50")}>Instructions</label>
                <textarea
                    placeholder="Step-by-step instructions..."
                    value={instructions}
                    onChange={lambda (e: ChangeEvent) { instructions = e.target.value; }}
                    style={dict(width="100%", padding="0.75rem", border="1px solid #bdc3c7", borderRadius="4px", boxSizing="border-box", fontSize="1rem", minHeight="120px")}
                />
            </div>
            <button
                onClick={lambda { addRecipe(); }}
                style={dict(padding="0.75rem 1.5rem", backgroundColor="#27ae60", color="white", border="none", borderRadius="4px", cursor="pointer", fontSize="1rem", fontWeight="bold")}
            >
                Save Recipe
            </button>
        </div>}

        {success and <div style={dict(backgroundColor="#e8f5e9", color="#2e7d32", padding="1rem", borderRadius="4px", marginBottom="1rem")}>{success}</div>}

        {len(recipes) == 0 and not showForm and <div style={dict(backgroundColor="white", padding="2rem", borderRadius="8px", textAlign="center", color="#7f8c8d")}>
            <p>No recipes yet. Create your first recipe!</p>
        </div>}

        <div style={dict(display="grid", gridTemplateColumns="repeat(auto-fill, minmax(300px, 1fr))", gap="1.5rem")}>
            {len(recipes) > 0 and [
                <div key={jid(r)} style={dict(backgroundColor="white", padding="1.5rem", borderRadius="8px", boxShadow="0 2px 4px rgba(0,0,0,0.1)", display="flex", flexDirection="column")}>
                    <h3 style={dict(margin="0 0 0.5rem 0", color="#2c3e50")}>{r.title}</h3>
                    <p style={dict(margin="0", color="#7f8c8d", fontSize="0.9rem")}>{len(r.ingredients)} ingredients</p>
                    {len(r.shared_with) > 0 and <p style={dict(margin="0.5rem 0 0 0", color="#27ae60", fontSize="0.9rem")}>Shared with {len(r.shared_with)}</p>}
                    <div style={dict(marginTop="auto", paddingTop="1rem", display="flex", gap="0.5rem")}>
                        <button
                            onClick={lambda { viewRecipe(jid(r)); }}
                            style={dict(flex="1", padding="0.5rem", backgroundColor="#3498db", color="white", textDecoration="none", border="none", borderRadius="4px", textAlign="center", cursor="pointer", fontSize="0.9rem")}
                        >
                            View
                        </button>
                        <button
                            onClick={lambda { if confirm("Delete this recipe?") { remove(jid(r)); } }}
                            style={dict(padding="0.5rem 1rem", backgroundColor="#e74c3c", color="white", border="none", borderRadius="4px", cursor="pointer", fontSize="0.9rem")}
                        >
                            Delete
                        </button>
                    </div>
                </div>
                for r in recipes
            ]}
        </div>
    </div>}

    {loggedIn and currentPage == "view" and selectedRecipe is not None and <div style={dict(padding="2rem", maxWidth="800px", margin="0 auto")}>
        <button
            onClick={lambda { currentPage = "list"; selectedRecipe = None; selectedRecipeId = ""; }}
            style={dict(color="#3498db", textDecoration="none", marginBottom="1rem", display="block", backgroundColor="transparent", border="none", cursor="pointer", fontSize="1rem")}
        >
            ← Back to recipes
        </button>

        {error and <div style={dict(backgroundColor="#ffe6e6", color="#c00", padding="1rem", borderRadius="4px", marginBottom="1rem")}>{error}</div>}
        {success and <div style={dict(backgroundColor="#e8f5e9", color="#2e7d32", padding="1rem", borderRadius="4px", marginBottom="1rem")}>{success}</div>}

        <div style={dict(backgroundColor="white", padding="2rem", borderRadius="8px", boxShadow="0 2px 4px rgba(0,0,0,0.1)", marginBottom="2rem")}>
            <h1 style={dict(margin="0 0 1rem 0", color="#2c3e50")}>{selectedRecipe.title}</h1>

            <h2 style={dict(fontSize="1.25rem", marginTop="1.5rem", color="#2c3e50")}>Ingredients</h2>
            <ul style={dict(lineHeight="1.8")}>
                {[<li key={ing}>{ing}</li> for ing in selectedRecipe.ingredients]}
            </ul>

            <h2 style={dict(fontSize="1.25rem", marginTop="1.5rem", color="#2c3e50")}>Instructions</h2>
            <p style={dict(whiteSpace="pre-wrap", lineHeight="1.6")}>{selectedRecipe.instructions}</p>
        </div>

        {selectedRecipe.owner_username == username and <div style={dict(backgroundColor="white", padding="2rem", borderRadius="8px", boxShadow="0 2px 4px rgba(0,0,0,0.1)")}>
            <h2 style={dict(marginTop="0", color="#2c3e50")}>Share Recipe</h2>
            <p style={dict(color="#7f8c8d", marginBottom="1rem")}>Share this recipe with other users by their username</p>

            <div style={dict(marginBottom="1rem", display="flex", gap="0.5rem")}>
                <input
                    placeholder="Username to share with"
                    value={shareUsername}
                    onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                    style={dict(flex="1", padding="0.75rem", border="1px solid #bdc3c7", borderRadius="4px", fontSize="1rem")}
                />
                <button
                    onClick={lambda { share(); }}
                    style={dict(padding="0.75rem 1.5rem", backgroundColor="#3498db", color="white", border="none", borderRadius="4px", cursor="pointer", fontSize="1rem", fontWeight="bold")}
                >
                    Share
                </button>
            </div>

            {len(selectedRecipe.shared_with) > 0 and <div>
                <h3 style={dict(marginTop="1rem", color="#2c3e50")}>Shared with:</h3>
                <ul style={dict(listStyle="none", padding="0")}>
                    {[
                        <li key={u} style={dict(display="flex", justifyContent="space-between", alignItems="center", padding="0.75rem", backgroundColor="#ecf0f1", marginBottom="0.5rem", borderRadius="4px")}>
                            <span>{u}</span>
                            <button
                                onClick={lambda { unshare(u); }}
                                style={dict(padding="0.25rem 0.75rem", backgroundColor="#e74c3c", color="white", border="none", borderRadius="4px", cursor="pointer", fontSize="0.9rem")}
                            >
                                Unshare
                            </button>
                        </li>
                        for u in selectedRecipe.shared_with
                    ]}
                </ul>
            </div>}
        </div>}
    </div>}
    </>
}
