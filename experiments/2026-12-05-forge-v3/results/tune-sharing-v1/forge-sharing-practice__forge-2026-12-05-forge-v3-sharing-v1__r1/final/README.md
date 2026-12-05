# Shared Documents App

A full-stack Jac web application for managing and sharing documents. Users can create, edit, and save documents, then share specific documents with other users by username.

## Features

✅ **User Authentication**
- Sign up and log in with username/password
- Password validation (8+ characters, no common passwords)
- Per-user data isolation

✅ **Document Management**
- Create documents with title and content
- Edit and save documents
- Delete documents
- List all personal documents

✅ **Document Sharing**
- Share a specific document with another user by their username
- Shared users can view but not edit shared documents
- Complete data isolation - shared users only see shared documents, not your entire collection

## Project Structure

```
.
├── store.jac              # Backend: Document/Profile nodes, server functions
├── main.jac               # App wrapper with routing
├── pages/
│   ├── layout.jac         # Header with navigation and logout
│   ├── login.jac          # Sign up and log in page
│   └── (auth)/            # Protected pages (require login)
│       ├── index.jac      # List of my documents
│       ├── shared.jac     # List of documents shared with me
│       └── documents/[id].jac  # Edit a specific document
└── jac.toml               # Project configuration

```

## Running the App

### Start the server
```bash
jac run main.jac
```

The app will be available at `http://localhost:8000`

### Stop the server
```bash
pkill -f "jac-real"
```

## Usage

### Web Browser (Recommended)

1. Navigate to `http://localhost:8000/`
2. Sign up with a unique username and a strong password (8+ chars, not common)
3. After login, you'll see your documents page
4. Create a new document by entering a title and clicking "Create"
5. Click on any document to edit it
6. Click "Save" to persist changes
7. Use "Share this document" section to share with another user by their username
8. Click "Shared with me" in the navigation to see documents others shared with you

### API Testing (via curl)

#### Register a user
```bash
curl -X POST http://localhost:8000/user/register \
  -H "Content-Type: application/json" \
  -d '{
    "identities": [{"type": "username", "value": "alice"}],
    "credential": {"type": "password", "password": "AlicePwd2024!"}
  }'
```

**Response** (you'll get a JWT token):
```json
{
  "ok": true,
  "data": {
    "user_id": "...",
    "root_id": "...",
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
}
```

#### Log in
```bash
curl -X POST http://localhost:8000/user/login \
  -H "Content-Type: application/json" \
  -d '{
    "identities": [{"type": "username", "value": "alice"}],
    "credential": {"type": "password", "password": "AlicePwd2024!"}
  }'
```

## Technical Details

### Backend (Jac)

**Data Model:**
- `Profile` node: Stores username for each user, shared with READ access
- `Document` node: Stores title and content, can be shared individually

**Key Functions:**
- `add_document(title, content)` - Create a new document
- `list_documents()` - Get all personal documents
- `update_document(doc_id, title, content)` - Update a document
- `delete_document(doc_id)` - Delete a document
- `share_document(doc_id, username)` - Share with another user
- `list_shared_documents()` - Get documents shared with me
- `find_root_by_username(username)` - Look up user by username

**Data Isolation:**
- Each user has their own `root` node under which all their data lives
- The `:protect` decorator ensures only logged-in users can call functions
- Sharing uses `Jac.allow_root()` to grant READ access to specific nodes
- Shared documents are found by scanning other roots' connected documents

### Frontend (Jac + React)

**Pages:**
- `/login` - Public login/signup page
- `/` - Protected document list page
- `/documents/[id]` - Protected document editor
- `/shared` - Protected list of shared documents

**Client Libraries:**
- `jacSignup()`, `jacLogin()`, `jacLogout()` - Auth management
- `useParams()`, `useNavigate()`, `useLocation()` - React Router
- `Link`, `Outlet` - Page navigation

## Password Requirements

The auth system requires passwords to:
- Be at least 8 characters long
- Not be a common password (e.g., avoid "password123", "admin123")
- Not contain the username

✅ Good passwords: `AlicePwd2024!`, `xYz#2024Secure`, `BobRox2024!!!`
❌ Bad passwords: `password123`, `alice2024`, `admin`, `12345678`

## User Isolation

Each user's data is completely isolated:
- Each user gets their own root node in the graph
- Documents are linked from that root
- When you call `list_documents()`, you only see YOUR documents
- When you call `list_shared_documents()`, you only see documents OTHER users shared with you
- You can NEVER see another user's documents unless they explicitly share them

## Example Workflow

```
1. Alice signs up with password "AlicePwd2024!"
   → Alice gets root_A

2. Bob signs up with password "BobPwd2024!"
   → Bob gets root_B

3. Alice creates "Project Plan" document with content
   → Document D1 is linked from root_A

4. Alice shares "Project Plan" with Bob
   → Jac.allow_root(D1, UUID(root_B), "READ")

5. Bob logs in and goes to "Shared with me"
   → Can see "Project Plan" (D1)
   → Can see the content
   → Cannot edit it (READ only)

6. Bob's list_documents() still shows [] (no personal docs yet)
   → Bob only sees his OWN documents, not Alice's

7. Alice's list_documents() shows "Project Plan"
   → Alice can edit or delete her copy

```

## Known Issues / Limitations

- Currently all shared documents are read-only (no edit access for recipients)
- No revocation UI (but you can revoke via backend with `Jac.disallow_root()`)
- File uploads not supported (text documents only)
- No real-time collaboration

## Development

To rebuild after changes:
```bash
jac check .    # Check for type errors
jac build      # Build the app
```

To add a new page, create a file under `pages/(auth)/newpage.jac` with:
```jac
def:pub NewPage -> JsxPage {
    <div>
        <!-- Your content here -->
    </div>
}
```

Then add a link in `pages/layout.jac`:
```jac
<Link to="/newpage">New Page</Link>
```
