# Recipe Box - Jac Web App

A full-featured recipe management application with user authentication, private recipes, and recipe sharing by username.

## Features

- **User Authentication**: Sign up and log in with username and password
- **Private Recipes**: Save recipes with title, ingredients, and instructions
- **Recipe Sharing**: Share specific recipes with other users by username
- **Sharing Management**: View who recipes are shared with and revoke sharing
- **Recipe Editing**: Update recipes you own
- **Recipe Deletion**: Remove recipes you own
- **User Search**: Search for usernames when sharing recipes

## Running the App

```bash
# Build the app
jac build

# Run the development server
jac run main.jac

# The app will be available at http://localhost:8000/
# API server at http://localhost:8001/
```

## Project Structure

- **store.jac**: Backend server module with Recipe nodes and business logic
  - `add_recipe()`: Create new recipe
  - `list_recipes()`: Get user's recipes + shared recipes
  - `get_recipe()`: Get a specific recipe
  - `update_recipe()`: Edit recipe
  - `delete_recipe()`: Remove recipe
  - `share_recipe()`: Share with another user
  - `unshare_recipe()`: Stop sharing with user
  - `search_usernames()`: Find users by username

- **main.jac**: App entry point, imports and exports pages

- **pages/layout.jac**: Main layout with navigation header and logout button

- **pages/login.jac**: Authentication page with sign up and log in

- **pages/auth/index.jac**: Recipe list page (requires login)
  - Shows owned recipes + recipes shared with user
  - Create new recipes inline
  - Quick delete button for owned recipes

- **pages/auth/recipe/[id].jac**: Recipe detail page (requires login)
  - View full recipe with ingredients and instructions
  - Edit owned recipes
  - Share/unshare with other users
  - User search with autocomplete during sharing

## Usage Workflow

1. **Sign Up**: Create a new account with username and password (8+ characters)
2. **Log In**: Use your credentials to log in
3. **Create Recipes**: Click "New Recipe" to add recipes with title, ingredients, and instructions
4. **Share**: Click "View" on any recipe, then "Share Recipe" to find and share with other users
5. **Manage**: View who has access to your recipes and revoke sharing anytime
6. **Receive**: See recipes others have shared with you in your recipe list

## Data Model

- **Recipe nodes** are stored in a global persistent graph
- Each recipe has:
  - `title`: Recipe name
  - `owner`: Username of the creator
  - `ingredients`: List of ingredient strings
  - `instructions`: Full instruction text
  - `shared_with`: List of usernames recipes are shared with

- Authentication uses Jac's built-in `jacLogin` and `jacSignup` functions
- Each user has a protected scope for their data accessed via the `:protect` decorator
- Recipes are shared by username - users search for other account names to share with

## Key Technologies

- **Jac 0.39.2**: Full-stack framework for type-safe web apps
- **React 19**: Client-side UI framework
- **TypeScript**: Type safety throughout
- **Persistent Graph**: Jac's data persistence layer for recipes

## Security

- Passwords: 8+ character minimum, complexity requirements enforced by Jac auth
- Authentication: Protected endpoints only accessible to logged-in users
- Data Isolation: Recipes can only be accessed by owners or users they're explicitly shared with
- Private by Default: Recipes are never visible to anyone unless explicitly shared
