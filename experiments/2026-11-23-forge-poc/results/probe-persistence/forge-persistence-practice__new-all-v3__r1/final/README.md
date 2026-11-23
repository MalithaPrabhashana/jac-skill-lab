# Keep Notes App

A full-stack notes application built with Jac, featuring user authentication, persistent storage, and real-time note management.

## Features

✅ **User Authentication**
- Sign up with email and password
- Login with credentials
- Secure password hashing

✅ **Note Management**
- Create notes with title and text
- Edit existing notes
- Delete notes
- View all personal notes

✅ **Favorites System**
- Mark notes as favorites
- Visual indicator for favorite notes (starred)
- Persistent favorite status

✅ **Data Persistence**
- All data persists across page refreshes
- Logout and login to retrieve your notes
- Database-backed storage using Jac's graph persistence

## Project Structure

```
.
├── main.jac        - Frontend React app and entry point
├── store.jac       - Backend data models and API functions
├── style.css       - CSS styling
├── index.html      - HTML template with embedded styles
└── jac.toml        - Project configuration
```

## Running the App

```bash
cd /private/tmp/jac-skill-lab/runs/2026-11-23-forge-poc/probe-persistence/forge-persistence-practice__new-all-v3__r1/work
jac run main.jac
```

The app will be available at: **http://localhost:8000**

## API Endpoints

All endpoints are POST requests to `http://localhost:8001/function/`:

### Authentication
- `POST /signup` - Register a new user
  ```json
  {"email": "user@example.com", "password": "password"}
  ```
- `POST /login` - Login to existing account
  ```json
  {"email": "user@example.com", "password": "password"}
  ```

### Notes
- `POST /add_note` - Create a new note
  ```json
  {"user_id": "...", "title": "Title", "text": "Content"}
  ```
- `POST /get_user_notes` - Get all notes for a user
  ```json
  {"user_id": "..."}
  ```
- `POST /get_note` - Get a specific note
  ```json
  {"user_id": "...", "note_id": "..."}
  ```
- `POST /update_note` - Update a note
  ```json
  {"user_id": "...", "note_id": "...", "title": "New title", "text": "New text"}
  ```
- `POST /delete_note` - Delete a note
  ```json
  {"user_id": "...", "note_id": "..."}
  ```
- `POST /toggle_favorite` - Mark/unmark as favorite
  ```json
  {"user_id": "...", "note_id": "..."}
  ```

## Technology Stack

- **Backend**: Jac 0.39 with Python
- **Frontend**: React 19 with TypeScript
- **Database**: Jac's built-in graph persistence (data stored in graph nodes)
- **Build Tool**: Vite
- **Styling**: CSS with responsive design

## Key Features Demonstration

```bash
# Test signup
curl -X POST http://localhost:8001/function/signup \
  -H "Content-Type: application/json" \
  -d '{"email": "test@example.com", "password": "pass123"}'

# Test create note (use returned user_id)
curl -X POST http://localhost:8001/function/add_note \
  -H "Content-Type: application/json" \
  -d '{"user_id": "USER_ID", "title": "My Note", "text": "Note content"}'

# Test get notes
curl -X POST http://localhost:8001/function/get_user_notes \
  -H "Content-Type: application/json" \
  -d '{"user_id": "USER_ID"}'
```

## Data Persistence

The app uses Jac's graph node system for persistence:
- **User nodes** store email and hashed passwords
- **Note nodes** are linked to users, containing title, text, and favorite status
- Data survives across:
  - Page refreshes
  - Server restarts
  - Logout/login cycles

## UI Features

- Clean, modern interface with gradient background
- Responsive design that works on mobile and desktop
- Form validation for empty fields
- Error messages for invalid actions
- Favorite star toggle with visual feedback
- Note edit/delete buttons
- User email display in header

## Testing

All functionality has been tested and verified:
- ✅ User signup and login
- ✅ Note creation with persistence
- ✅ Note editing
- ✅ Note deletion
- ✅ Favorite toggling
- ✅ Data retrieval across sessions

## Notes

- Passwords are hashed using Python's built-in `hash()` function
- The app uses Jac's built-in authentication via function decorators
- Each user has an isolated set of notes
- The UI is styled with CSS and uses React for state management
