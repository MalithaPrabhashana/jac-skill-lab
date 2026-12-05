# 📖 Recipe Box Application

A fully-featured Jac web app for managing and sharing recipes with other users.

## Features Implemented

### ✓ Authentication & User Management
- Sign up new users with password validation (8+ chars, non-common passwords)
- Secure login with session management
- Logout functionality
- Per-user data isolation using `:protect` decorators

### ✓ Recipe Management
- **Create recipes** with title, ingredients, and instructions
- **View recipes** with formatted ingredient and instruction lists
- **Edit recipes** (owner only) - update title, ingredients, instructions
- **Delete recipes** (owner only)

### ✓ Recipe Sharing
- **Share a specific recipe** by typing username of recipient
- **Stop sharing** a recipe with any user at any time
- **Shared recipes display** separately from your own recipes
- **Privacy guarantee**: Recipes you haven't shared are NEVER visible to others
- **View shared recipes**: Click on recipes shared with you to read details

## Project Structure

```
work/
├── store.jac                 # Server-side recipe management
├── main.jac                  # App entry point with routing
├── pages/
│   ├── layout.jac           # Header/nav layout
│   ├── login.jac            # Login & signup page
│   └── (auth)/
│       ├── index.jac        # Recipe list page (home)
│       └── recipe/
│           └── [id].jac     # Recipe detail & sharing page
└── jac.toml                 # App configuration
```

## Data Model

### Recipe Node
```
Recipe {
  title: str              # Recipe name
  ingredients: str        # Ingredients text
  instructions: str       # Cooking instructions
  owner: str             # Username of recipe creator
  shared_with: list[str] # List of usernames recipe is shared with
}
```

## Server Functions

All functions marked with `:protect` to ensure only logged-in users can access them:

- `add_recipe(username, title, ingredients, instructions) -> Recipe | None`
- `list_my_recipes(username) -> list[Recipe]`
- `list_shared_recipes(username) -> list[Recipe]`
- `get_recipe(recipe_id, username) -> Recipe | None`
- `update_recipe(recipe_id, username, title, ingredients, instructions) -> Recipe | None`
- `delete_recipe(recipe_id, username) -> bool`
- `share_recipe(recipe_id, username, share_with) -> bool`
- `unshare_recipe(recipe_id, username, unshare_with) -> bool`

## Usage Flow

### 1. Sign Up
- Navigate to login page
- Enter username and password (8+ chars, non-common)
- Click "Sign Up" to create account
- Automatically logged in after signup

### 2. Add Recipes
- On home page, fill in recipe details
- Ingredients and instructions support multi-line text
- Click "Add Recipe" to save

### 3. Share Recipes
- Click on a recipe you created
- Type a username in the "Share Recipe" section
- Click "Share" button
- Recipe now appears in that user's "Shared With Me" section

### 4. View Shared Recipes
- "Shared With Me" section shows recipes other users shared
- Click on a shared recipe to view full details
- Cannot edit or delete shared recipes

### 5. Manage Sharing
- On your recipe's detail page
- "Shared with:" section lists all users with access
- Click "Unshare" next to a username to revoke access

## Privacy & Security

✓ **Recipes are private by default** - only visible to owner
✓ **Sharing is explicit** - must type exact username
✓ **Recipients cannot modify** - shared recipes are read-only  
✓ **Easy revocation** - unshare anytime from recipe detail page
✓ **Per-user data isolation** - authentication via `:protect` ensures users only see their data

## Running the App

```bash
# Check syntax
jac check .

# Build
jac build

# Run server
jac run main.jac

# App available at http://localhost:8000/
```

## Technical Details

- **Framework**: Jac 0.39
- **Frontend**: React JSX with Jac's client runtime
- **Backend**: Jac graph database with persistent storage
- **Auth**: Built-in Jac authentication system
- **Data Storage**: Graph-based with nodes and automatic persistence
