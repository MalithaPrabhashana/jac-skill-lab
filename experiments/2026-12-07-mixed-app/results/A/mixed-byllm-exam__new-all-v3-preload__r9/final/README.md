# Team Inbox with AI Message Analysis

A multi-user shared inbox app where team members can collect customer messages, automatically analyze them with AI, and share specific messages with teammates.

##Features

### ✅ Core Functionality Implemented

1. **User Authentication**
   - Sign up with username and password (8+ characters, non-common passwords)
   - Log in to existing account
   - Secure per-user sessions

2. **Personal Message Inbox**
   - Paste customer messages into the app
   - Automatic AI analysis of each message generating:
     - **Title**: 5-10 word summary (e.g., "Billing issue needs resolution")
     - **Key Points**: 2-3 bullet points of main ideas
     - **Sentiment**: Positive/Negative/Neutral classification with visual indicators

3. **Message Management**
   - View full message text
   - See analysis results with color-coded sentiment badges
   - Delete messages from inbox
   - Messages persist across reloads

4. **Team Collaboration**
   - Share individual messages with teammates by username
   - Recipients receive shared messages with attribution
   - Shared messages appear separate from personal inbox
   - Privacy maintained - shared messages don't expose other messages

##Architecture

### Server (`store.jac`)

**Data Models:**
- `Message` node: Contains text, title, key_points, sentiment, shared_from attribution
- `Sentiment` enum: POSITIVE, NEGATIVE, NEUTRAL

**AI Analysis:**
- `analyze_message()`: Uses byLLM with gpt-4o-mini (or mock LLM for testing)
- Generates structured `MessageAnalysis` with title, key_points, and sentiment

**Server Functions (`:protect` = login required):**
- `add_message(text: str)`: Add and analyze a customer message
- `list_messages()`: Get all messages in user's inbox
- `get_message(id: str)`: Retrieve single message details
- `remove_message(id: str)`: Delete a message
- `share_message(id: str, recipient_username: str)`: Copy message to teammate's inbox

### Client Pages

**pages/login.jac** - `/login`
- Username/password input fields
- Toggle between sign-up and log-in modes
- Form validation and error messages

**pages/(auth)/index.jac** - `/` (login required)
- Text area to paste customer messages
- "Add & Analyze" button (shows "Analyzing..." while processing)
- List of all messages with:
  - Linked title (clickable to view details)
  - Key points displayed inline
  - Sentiment badge (green/red/gray)
  - Delete button

**pages/(auth)/messages/[id].jac** - `/messages/:id` (login required)
- Full message text in monospace formatting
- Detailed key points list
- Sentiment analysis with explanation
- "Share with Teammate" section:
  - Input field for teammate username
  - Share button with loading state
  - Success/error feedback
- "Delete Message" button with confirmation
- Back link to inbox

**pages/layout.jac** - Layout wrapper
- Navbar with "Inbox" link
- "Log out" button (shows only when logged in)
- Responsive styling

### main.jac
- Imports all server modules
- Provides app wrapper for page routing

## Usage

1. **Starting the app:**
   ```bash
   cd /path/to/app
   jac build                 # Build the app
   jac run main.jac         # Start development server
   # Visit http://localhost:8000
   ```

2. **First time setup:**
   - Click "Sign up" at login screen
   - Enter username and password (8+ characters)
   - Account created automatically

3. **Adding messages:**
   - Paste customer message in text area
   - Click "Add & Analyze"
   - App calls OpenAI gpt-4o-mini to generate:
     - Title
     - Key points
     - Sentiment
   - Message appears in inbox with analysis

4. **Viewing message details:**
   - Click on message title in inbox
   - View full text, key points, and sentiment
   - Share with teammate or delete

5. **Sharing with team:**
   - Open message details
   - Type teammate's username
   - Click "Share"
   - Message copied to their inbox with your name as sender

## Data Storage

- Each user's messages stored in isolated, per-user graph nodes
- Persistent across server restarts (stored in `.jac/data`)
- Shared messages include attribution (which user shared it)
- No cross-user access except for shared messages

##AI Analysis Details

The app uses semantic descriptions to guide the LLM:

```
"Analyze a customer message: (1) Generate a short title (5-10 words). 
(2) Extract 2-3 key points. (3) Determine if the customer is positive, 
negative, or neutral."
```

The LLM returns structured `MessageAnalysis` object with:
- `title: str` - Brief summary  
- `key_points: list[str]` - Extracted main points
- `sentiment: Sentiment` - Enum (POSITIVE, NEGATIVE, NEUTRAL)

## Configuration

**jac.toml** - Already configured for web app with:
- Authentication enabled
- Database ready
- File-based routing in `pages/` directory

**Environment:**
- Uses OpenAI-compatible API with model `gpt-4o-mini`
- API key read from `OPENAI_API_KEY` environment variable
- Falls back to MockLLM for testing (pre-populated with sample analyses)

## File Structure

```
.
├── main.jac                           # App entry, routes pages
├── store.jac                          # Server functions & data models
├── pages/
│   ├── layout.jac                    # Main layout wrapper
│   ├── login.jac                     # /login route
│   └── (auth)/                       # Protected pages (require login)
│       ├── index.jac                 # / - inbox
│       └── messages/
│           └── [id].jac              # /messages/:id - message detail
└── jac.toml                          # Jac project config
```

## Limitations & Future Enhancements

**Current:**
- Messages are text-only (no attachments)
- Sharing is by username entry (no search/autocomplete)
- No message categories or labeling
- No comment/discussion on messages
- Shared inbox view is not implemented (need to load separately)

**Possible enhancements:**
- Rich text formatting for messages
- Search and filtering
- Sentiment trend charts
- Automated routing/labeling based on AI analysis
- Email notifications for shared messages
- Message archiving and bulk operations
- Custom AI prompts per team

## Testing

The app was built with:
- `jac check .` - Syntax validation (all files pass)
- `jac build` - Compilation to bytecode
- MockLLM for consistent testing without API calls

To test without real AI:
```jac
glob llm = MockLLM(outputs=[
    MessageAnalysis(title="Test title", key_points=["Point 1"], sentiment=Sentiment.POSITIVE),
    // ...
]);
```

## Deployment

Build once, run anywhere:
```bash
jac build                    # Creates dist/teaminbox.jab (871KB)
jac run dist/teaminbox.jab   # Runs the sealed app
```

No runtime dependencies needed beyond Jac framework.
