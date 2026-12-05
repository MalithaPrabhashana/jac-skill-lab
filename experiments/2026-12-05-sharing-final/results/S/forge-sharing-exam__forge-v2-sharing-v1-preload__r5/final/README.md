# Recipe Box 🍳

A multi-user recipe management web app built with Jac. Store your favorite recipes, share them with friends, and discover recipes shared with you.

## Features

- **User Accounts**: Sign up, log in, and manage your account
- **Recipe Management**: Create, view, and delete your own recipes
- **Share Recipes**: Share specific recipes with other users by username
- **Shared Recipes**: View recipes that others have shared with you (read-only)
- **Per-User Data**: All your recipes are private unless you explicitly share them

## Getting Started

### Prerequisites

- Jac 0.39.2+ installed
- Node.js and npm (for dependencies)

### Installation & Running

```bash
# Install dependencies
jac install

# Check the code for errors
jac check .

# Build the application
jac build

# Run the server (opens at http://localhost:8000)
jac run main.jac
```

The app will be available at `http://localhost:8000/`

### Stop the Server

```bash
pkill -f "jac-real"
```

## How to Use

### 1. Sign Up

1. Open `http://localhost:8000/`
2. Enter a username and password (8+ characters, not a common password)
3. Click "Sign up"
4. You'll automatically be logged in

### 2. Add Recipes

1. On the home page ("My Recipes"), fill in:
   - **Recipe Title**: Name of your recipe
   - **Ingredients**: List each ingredient on a separate line
   - **Instructions**: Step-by-step cooking instructions
2. Click "Save Recipe"
3. Your recipe appears in your recipe list

### 3. Share a Recipe

1. Click "View & Share" on any recipe in your list
2. Under "Share Recipe", enter the username of the person you want to share with
3. Click "Share"
4. The recipe is now shared with that user (read-only)

### 4. Unshare a Recipe

1. On the recipe detail page, find "Shared With:" section
2. Click "Unshare" next to the username you want to revoke access for
3. That user can no longer see the recipe

### 5. View Shared Recipes

1. Click "Shared With Me" in the navigation
2. All recipes that other users have shared with you appear here
3. You can read them but cannot edit or delete them

### 6. Delete a Recipe

1. Open a recipe by clicking "View & Share"
2. Click "Delete Recipe" at the bottom
3. The recipe is permanently deleted

## Architecture

### Server (store.jac)

- **Profile**: Stores username for user lookup
- **Recipe**: Stores recipe data (title, ingredients, instructions, sharing list)
- **Endpoints**:
  - `ensure_profile(username)`: Creates user profile after login
  - `add_recipe(title, ingredients, instructions)`: Create new recipe
  - `list_recipes()`: Get all recipes for current user
  - `get_recipe(recipe_id)`: Get specific recipe
  - `remove_recipe(recipe_id)`: Delete recipe
  - `share_recipe(recipe_id, username)`: Share recipe with another user
  - `unshare_recipe(recipe_id, username)`: Stop sharing with user
  - `shared_with_me()`: Get recipes shared by other users

### Pages (File-based routing)

- **pages/login.jac** (`/login`): Authentication page
- **pages/layout.jac**: Main layout with navigation header
- **pages/(auth)/index.jac** (`/`): Home page, list and add recipes
- **pages/(auth)/recipe/[id].jac** (`/recipe/:id`): Recipe detail and sharing
- **pages/(auth)/shared.jac** (`/shared`): View recipes shared with you

### Key Features

- **Per-User Data**: Each user has their own root in the graph, with their recipes stored there
- **Sharing**: Uses Jac's multi-user graph system where other users can traverse and see shared recipes
- **Protected Routes**: The (auth) folder ensures routes require login
- **Responsive UI**: Clean, simple interface with form handling and error messages

## Example Workflow

```
1. User alice@example.com signs up
2. Alice adds "Pasta Carbonara" recipe
3. Alice adds "Tiramisu" recipe
4. User bob@example.com signs up
5. Bob tries to access Alice's recipes - cannot see them (private)
6. Alice goes to Pasta Carbonara and shares it with "bob"
7. Bob clicks "Shared With Me" and sees "Pasta Carbonara"
8. Bob can read the recipe but cannot edit or delete it
9. Alice can later unshare by clicking "Unshare" on Bob's name
10. Bob no longer sees "Pasta Carbonara"
```

## Notes

- Recipes are stored in Jac's graph database (`.jac/data` directory)
- Sharing is based on usernames - both users must exist in the system
- Shared recipes are read-only for the recipient
- The `shared_with_me` endpoint scans all other users' roots to find shared recipes
- Each user's recipes are completely isolated except for explicit sharing

## Troubleshooting

### "Sign up failed" message
- Password must be 8+ characters and not be a common password
- Username might already be taken

### "Failed to share" message
- The username doesn't exist in the system
- You cannot share with yourself

### Recipes not appearing
- Make sure you're logged in
- Check "Shared With Me" to see recipes from other users
- Your recipes appear only under "My Recipes"

## Development

The app uses:
- **Jac 0.39.2**: Graph-based language for full-stack apps
- **React 19**: Client-side UI framework
- **React Router 6**: Client-side routing
- **Jac Web Framework**: Built-in authentication and multi-user support

For more information about Jac, see: https://github.com/Jaseci-Labs/jac
