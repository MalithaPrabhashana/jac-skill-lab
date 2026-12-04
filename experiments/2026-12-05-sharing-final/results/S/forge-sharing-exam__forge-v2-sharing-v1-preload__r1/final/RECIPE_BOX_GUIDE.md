# Recipe Box App - Complete Web App in Jac

A fully-featured recipe management app built with Jac 0.39, featuring user authentication, recipe storage, and secure per-user recipe sharing.

## Features

### Authentication
- **Sign up**: Create a new account with username and password (8+ characters, non-common passwords)
- **Log in**: Existing users can log in securely
- **Log out**: Sign out from any page
- **Per-user data**: Each user's recipes and profile are stored separately and isolated

### Recipe Management
- **Create recipes**: Add new recipes with title, ingredients (one per line), and cooking instructions
- **Edit recipes**: Update recipe content anytime
- **Delete recipes**: Remove recipes you no longer need
- **My Recipes page**: View all recipes you own

### Recipe Sharing
- **Share by username**: Enter another user's username to share one specific recipe
- **Share read-only**: Shared recipes can be viewed but not edited by recipients
- **Revoke access**: Stop sharing a recipe anytime
- **Shared with Me page**: View recipes shared with you by others, organized by owner
- **Privacy guarantee**: Unshared recipes are never visible to other users

## Project Structure

```
store.jac                 Server-side recipe and sharing logic
main.jac                  App entry point
pages/
  layout.jac             Header with navigation and logout
  login.jac              Sign up and log in page
  (auth)/
    index.jac            My Recipes list page
    recipes/[id].jac     Recipe detail, edit, and sharing
    shared.jac           Recipes shared with me
```

## How to Run

```bash
# From the app directory:
jac check .              # Verify all files compile
jac run main.jac         # Start development server on http://localhost:8000
```

The app will:
- Compile server and client code
- Start the Jac API server on port 8001
- Serve the web app on http://localhost:8000
- Watch for file changes and hot-reload

To stop: `pkill -f "jac-real"`

## Architecture

### Server (store.jac)
- `Profile` node: Stores username for sharing lookups (created on signup)
- `Recipe` node: Stores title, ingredients, instructions, and list of users it's shared with
- `ensure_profile()`: Creates user profile after login/signup
- `find_root_by_username()`: Looks up other users by username across all roots
- Recipe CRUD operations (add, list, get, delete)
- Sharing operations (share_recipe, unshare_recipe)
- Cross-root access: `allroots()` scan to find shared recipes

### Client Pages
1. **Login** - Sign up and log in forms
2. **My Recipes** - List and add recipes
3. **Recipe Detail** - Edit, save, delete, and manage sharing
4. **Shared with Me** - Browse recipes other users shared

## Key Design Decisions

1. **Manual sharing tracking**: Each recipe maintains a list of root IDs it's shared with. This provides easy unshare functionality.

2. **Profile-based lookup**: Store profile with username on each user's root, then search across `allroots()` to find target users.

3. **Read-only enforcement**: Shares are stored as a list; the grant system isn't used, so the app controls access in the data layer.

4. **Persistent storage**: Recipes attached to `root` persist across restarts. The graph is stored in `.jac/data/`.

## Testing the App

1. Create account: "alice" / "AlicePassword123"
2. Add recipe: "Chocolate Chip Cookies"
3. Create second account: "bob" / "BobPassword123"
4. Log in as Alice, share the cookie recipe with Bob
5. Log in as Bob, see the shared recipe on "Shared with Me"
6. Log in as Alice, revoke sharing
7. Log in as Bob, recipe disappears

## Customization

To add more recipe fields (prep time, servings, etc.):
1. Add fields to the `Recipe` node in store.jac
2. Update pages/(auth)/recipes/[id].jac to display and edit them

To add recipe categories, tags, or ratings, follow the same pattern of adding new nodes and edges.
