# Personal Journal App

A Jac web app for keeping personal journal entries with auto-save drafts and per-user data.

## Features

- **User Authentication**: Sign up and log in to keep your entries private
- **Auto-save Drafts**: Your work-in-progress entries are automatically saved to browser localStorage, so you won't lose them if you get distracted or the page reloads
- **Add Entries**: Write and save journal entries with timestamps
- **View All Entries**: See your past entries sorted by newest first
- **Delete Entries**: Remove entries you change your mind about
- **Per-user Data**: Only you can see your own journal entries

## Architecture

- **store.jac**: Server-side data model
  - `Entry` node stores journal text and timestamp
  - `:protect` functions ensure only logged-in users access their own data
  - `add_entry()`, `list_entries()`, `delete_entry()` server functions

- **main.jac**: App shell with routing setup

- **pages/layout.jac**: Shared layout with header and logout button

- **pages/login.jac**: Login and signup forms with error handling

- **pages/(auth)/index.jac**: Main journal page (auth-protected)
  - Entry form with real-time draft auto-saving to localStorage
  - List of past entries with delete buttons
  - EntryItem component for displaying individual entries

## Running the App

```bash
jac check .    # Verify syntax
jac build      # Build the app
jac run main.jac     # Start server on http://localhost:8000
```

## Testing the Features

1. Create an account and log in
2. Start typing an entry - notice the "(draft auto-saved)" indicator
3. If you reload the page, your draft persists in the textarea
4. Click "Save Entry" to add it to your journal
5. View your entries in the list below
6. Delete entries with the Delete button
7. Log out and log back in - your entries persist (stored server-side)
8. Your drafts survive page reloads (stored in localStorage)

## Technical Details

- Uses Jac's `:protect` for per-user server functions
- localStorage for draft persistence on the client
- File-based routing with pages/ directory
- Authentication built into Jac web framework
- Timestamps stored as milliseconds since epoch for accurate sorting
