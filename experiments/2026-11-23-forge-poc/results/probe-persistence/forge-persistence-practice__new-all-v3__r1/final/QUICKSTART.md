# Keep Notes - Quick Start

## What You Got

A complete, fully-functional notes application with:
- ✅ User signup and login
- ✅ Create/edit/delete notes
- ✅ Mark notes as favorites  
- ✅ All data persists across page refreshes and logouts

## Run the App

```bash
cd /private/tmp/jac-skill-lab/runs/2026-11-23-forge-poc/probe-persistence/forge-persistence-practice__new-all-v3__r1/work
jac run main.jac
```

Then open: **http://localhost:8000**

## First Time Use

1. Click "Don't have an account? Sign Up"
2. Enter email and password
3. Click "Sign Up"
4. Create a note with title and text
5. See your note appear in the list below
6. Click the star to mark as favorite (turns gold)
7. Click "Edit" to update the note
8. Click "Delete" to remove it
9. Click "Log Out" at top right - your notes stay saved!
10. Log back in with same email/password - notes are still there

## Features at a Glance

| Feature | How to Use |
|---------|-----------|
| **Sign Up** | Email + password on first screen |
| **Log In** | Same email/password again |
| **Create Note** | Fill in title & text, click "Create Note" |
| **Edit Note** | Click "Edit" button on any note |
| **Delete Note** | Click "Delete" button on any note |
| **Favorite** | Click star icon (☆ → ★) |
| **Log Out** | Click "Log Out" in top right |

## Data Persistence

Your notes:
- 💾 Stay after browser refresh
- 💾 Stay after logout/login
- 💾 Survive server restarts
- 🔒 Are private to your account

## Technical Details

**Built with:**
- Jac 0.39 (backend)
- React 19 (frontend)
- Graph database (data storage)

**Files:**
- `main.jac` - React app + UI
- `store.jac` - User accounts & notes
- `style.css` - Styling
- `index.html` - HTML wrapper

**APIs:**
- POST `/signup` - Create account
- POST `/login` - Sign in
- POST `/add_note` - Create note
- POST `/update_note` - Edit note
- POST `/delete_note` - Remove note
- POST `/toggle_favorite` - Mark as favorite
- POST `/get_user_notes` - Get all notes

## Need Help?

See `README.md` for full documentation and API details.
See `TESTING_RESULTS.md` for verification that all features work.

## Sample Test

Create a user and note via API:

```bash
# Signup
USER_ID=$(curl -s -X POST http://localhost:8001/function/signup \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"pass123"}' | \
  sed -n 's/.*"_jac_id": "\([^"]*\)".*/\1/p')

# Create note
curl -s -X POST http://localhost:8001/function/add_note \
  -H "Content-Type: application/json" \
  -d "{\"user_id\":\"$USER_ID\",\"title\":\"Test\",\"text\":\"Hello\"}"

# Get notes
curl -s -X POST http://localhost:8001/function/get_user_notes \
  -H "Content-Type: application/json" \
  -d "{\"user_id\":\"$USER_ID\"}"
```

Enjoy! 🎉
