# Recipe Box - A Jac Web App

A full-stack recipe management app built with Jac 0.39, featuring user authentication, recipe CRUD operations, and secure cross-user recipe sharing.

## Features

- **User Authentication**: Sign up and log in with usernames and passwords
- **Per-User Data Isolation**: Each user's recipes are stored privately under their own root
- **Recipe Management**: Create, edit, view, and delete recipes with title, ingredients, and instructions
- **Recipe Sharing**: Share specific recipes with other users by typing their username
- **Shared Recipes View**: View recipes that other users have shared with you
- **Revoke Sharing**: Stop sharing a recipe with specific users at any time
- **Privacy**: Only shared recipes are visible to other users; unshared recipes remain completely private

## Project Structure

```
pages/
  layout.jac              # App shell with navigation header
  login.jac               # Sign up / Log in page
  (auth)/
    index.jac             # My Recipes list page
    shared-with-me.jac    # View recipes shared with me
    recipe/
      [id].jac            # Recipe detail, edit, and share page

main.jac                  # App entry point and pages setup
store.jac                 # Server-side logic and data models
```

## Running the App

```bash
cd /private/tmp/jac-skill-lab/runs/2026-12-05-sharing-final/S/forge-sharing-exam__forge-v2-sharing-v1-preload__r4/work

# Check and build
jac check .
jac build

# Run the server
jac run main.jac

# App available at http://localhost:8000
```

## Usage

### 1. Sign Up
- Click "Need an account? Sign Up"
- Enter a username and password (min 8 characters, should include uppercase, lowercase, numbers)
- Click "Sign Up"

### 2. Create a Recipe
- On the "My Recipes" page, enter a recipe title
- Click "Create Recipe"
- Click on the recipe to edit it
- Add ingredients and instructions
- Click "Save Recipe"

### 3. Share a Recipe
- Open a recipe you created
- In the "Share Recipe" section, enter another user's username
- Click "Share"
- The recipe is now visible to that user in their "Shared with Me" page

### 4. Stop Sharing
- Open a shared recipe
- In the "Shared with" section, click "Stop" next to the username
- The recipe is immediately removed from their view

## Technical Implementation

### Authentication
- Uses Jac's built-in multi-user system with `:protect` decorators
- User profiles are stored and made searchable with `grant(profile, level=AccessLevel.READ)`
- Each user can only access their own root and recipes granted to them

### Data Model
- `Profile`: Stores username for each user, made readable for user lookup
- `Recipe`: Stores title, ingredients, instructions; linked to user's root
- `Sharing`: Tracks who each recipe is shared with (for revocation tracking)

### Sharing Mechanism
- When sharing is initiated, a `Sharing` record is created under the owner's root
- The `shared_with_me()` function scans all user roots to find recipes the current user can access
- Sharing can be revoked by deleting the corresponding `Sharing` record

### Pages & Routing
- `/login` - Authentication page (redirects to home if already logged in)
- `/` - My recipes list (requires login)
- `/recipe/:id` - Recipe detail, edit, and share (requires login)
- `/shared-with-me` - Recipes shared with me (requires login)

## Key Files

- `store.jac` - Server functions and data models:
  - `ensure_profile()` - Create user profile after login
  - `add_recipe()`, `update_recipe()`, `delete_recipe()` - Recipe CRUD
  - `share_recipe()`, `stop_sharing_recipe()`, `get_sharing_list()` - Sharing management
  - `shared_with_me()` - Fetch recipes shared with current user

- `pages/layout.jac` - Navigation and logout button
- `pages/login.jac` - User authentication UI
- `pages/(auth)/index.jac` - Recipe creation and listing
- `pages/(auth)/recipe/[id].jac` - Recipe detail and sharing UI
- `pages/(auth)/shared-with-me.jac` - View shared recipes

## Notes

- Recipes are attached to the user's root node, so they persist across app restarts
- The app uses Jac's built-in graph storage - no external database needed
- Sharing is based on node-level access control; shared recipes remain read-only for recipients
- Passwords are validated by Jac's auth system (minimum 8 characters, complexity requirements)
