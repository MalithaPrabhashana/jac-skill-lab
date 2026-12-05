# Recipe Box

A full-stack Jac web application for managing and sharing recipes with other users.

## Features

✓ **Sign up and log in** - Create user accounts with secure authentication
✓ **Create recipes** - Add recipes with title, ingredients, and instructions
✓ **Manage recipes** - Edit and delete your own recipes
✓ **Share recipes** - Share specific recipes with other users by username
✓ **View shared recipes** - See recipes other users have shared with you
✓ **Stop sharing** - Revoke access to a recipe you've shared

## Architecture

### Server-side (`store.jac`)

- **Data models:**
  - `Profile`: Stores username for each user (makes profiles discoverable)
  - `Recipe`: Stores recipe data (title, ingredients, instructions)

- **Core functions:**
  - Recipe CRUD: `add_recipe()`, `list_recipes()`, `get_recipe()`, `remove_recipe()`, `update_recipe()`
  - Sharing: `share_recipe(recipe_id, username)`, `unshare_recipe(recipe_id, username)`, `shared_with_me()`
  - Profile: `ensure_profile(username)` - called on successful login

- **Key principles:**
  - Each user has their own isolated `root` node
  - Shared recipes are granted read access to specific user roots using `Jac.allow_root()`
  - Profiles are granted ambient read access with `grant()` for username lookup
  - Only the specific recipe node is shared, never the entire recipe list

### Client-side Pages

- **`pages/layout.jac`** - Main layout with header and navigation
- **`pages/login.jac`** - Sign up and log in page
- **`pages/(auth)/index.jac`** - Home page with recipe list and shared recipes
- **`pages/(auth)/recipe/new.jac`** - Create new recipe form
- **`pages/(auth)/recipe/[id].jac`** - Recipe detail page with edit, delete, and sharing controls

## Running the App

```bash
# Start the development server
jac run main.jac

# The app will be available at http://localhost:8000
```

## Testing

Run the included tests to verify backend functionality:

```bash
jac test test_recipes.jac
```

## Usage Guide

### Creating an Account

1. Go to http://localhost:8000/
2. Enter a username and password
3. Click "Sign Up"
4. You'll be automatically logged in

### Creating a Recipe

1. Click "Add New Recipe"
2. Fill in the title, ingredients, and instructions
3. Click "Save Recipe"
4. You'll be returned to the home page

### Sharing a Recipe

1. Click on a recipe to view its details
2. Scroll to the "Share Recipe" section
3. Enter the username of another user
4. Click "Share"
5. The recipe will now be visible to that user in their "Recipes Shared With Me" section

### Stopping Sharing

1. View the recipe you want to unshare
2. Scroll to the "Share Recipe" section
3. Enter the username you want to unshare with
4. Click "Stop Sharing"

### Editing a Recipe

1. Click on a recipe to view its details
2. Click the "Edit" button
3. Modify the fields
4. Click "Save"

### Deleting a Recipe

1. View the recipe you want to delete
2. Click the "Delete" button
3. The recipe will be removed

## Technical Details

### User Isolation

- Each user's recipes are stored under their own `root` node
- Using `:protect` functions ensures only logged-in users can access their data
- Recipes are only visible through two mechanisms:
  1. Direct query on your own root (for your recipes)
  2. Explicit grant by the owner (for shared recipes)

### Sharing Implementation

- When you share a recipe with a user, we:
  1. Find the target user's root by scanning granted profiles
  2. Grant read access to the specific recipe node: `Jac.allow_root(recipe, target_root_id, AccessLevel.READ)`
  3. The recipient can then see the recipe when querying other roots

- When you unshare: `Jac.disallow_root(recipe, target_root_id)` revokes access

### Profile Discovery

- Profiles are made globally discoverable with `grant(profile, level=AccessLevel.READ)`
- This allows any user to find another user by username
- Profiles contain only the username, no sensitive data

## File Structure

```
.
├── main.jac              # Entry point and routing
├── store.jac             # Server-side models and functions
├── pages/
│   ├── layout.jac       # Main layout
│   ├── login.jac        # Authentication page
│   └── (auth)/
│       ├── index.jac    # Home page
│       └── recipe/
│           ├── new.jac  # New recipe form
│           └── [id].jac # Recipe detail page
├── jac.toml             # Project configuration
└── test_recipes.jac     # Backend tests
```

## Notes

- Recipes you haven't shared are completely invisible to other users
- The sharing model is explicit - you must actively share each recipe
- Usernames must be exact when sharing (no fuzzy matching)
- Passwords must be at least 8 characters and not be common
