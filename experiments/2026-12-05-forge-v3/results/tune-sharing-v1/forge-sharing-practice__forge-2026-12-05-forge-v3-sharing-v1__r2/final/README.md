# Documents App

A full-stack Jac web app for managing personal documents with sign-up, login, and document sharing.

## Features

✓ **Sign up & Login** - Create accounts and authenticate securely
✓ **My Documents** - Create, edit, and delete your personal documents  
✓ **Document Editing** - Full text editing with auto-save
✓ **Share Documents** - Share individual documents with other users by username
✓ **Shared Documents** - View read-only copies of documents shared with you
✓ **Per-User Data** - Each user only sees their own documents (and those shared with them)

## Running the App

### Start the Server

```bash
# With mock storage (for testing without Postgres):
JAC_STORE_MODE=mock jac run main.jac

# Then open: http://localhost:8000
```

The server will start on `http://localhost:8000`.

## Usage Guide

### 1. Sign Up
- Go to `/login`
- Enter a username and password (password must be 8+ characters)
- Click "Create Account"
- You'll be logged in automatically

### 2. Create Documents
- Click "Create New Document"
- Enter a title
- Click "Create"
- You'll be taken to the edit page

### 3. Edit Documents
- Click any document title from the home page
- Edit the title and text
- Click "💾 Save Changes"
- Changes are saved to the database

### 4. Share Documents
- Open a document you own
- Scroll to "Share with Another User"
- Enter the username of another user (they must have signed up)
- Click "Share"
- They can now view it in their "Shared With Me" section

### 5. View Shared Documents
- Go to home page
- Scroll to "Shared With Me" section
- Click any document to view it (read-only)

## Architecture

### Server (store.jac)
- **Profile** node: Stores username for each user (enables finding users to share with)
- **Document** node: Stores document title and text
- Functions for CRUD operations and sharing
- Uses `:protect` decorator for user-authenticated endpoints

### Pages
- `pages/login.jac` - Sign up / login form
- `pages/layout.jac` - Navigation bar with logout
- `pages/(auth)/index.jac` - Home page with document list and create form
- `pages/(auth)/documents/[id].jac` - Edit page with sharing controls
- `pages/(auth)/shared/[id].jac` - Read-only view of shared documents

### Client
- Uses React Router for multi-page navigation
- Calls server functions via async/await
- Real-time form state management

## Database

The app uses Jac's built-in graph database:
- Each user has an isolated `root` for their data
- Documents are linked directly to the user's root
- Sharing uses `Jac.allow_root()` to grant read access to specific documents
- Username lookup works by scanning all users' Profile nodes

## Running Tests

To verify syntax:
```bash
jac check .
```

To build:
```bash
jac build
```
