# Team Inbox - Shared Customer Message Manager

A full-stack Jac web app for teams to manage customer messages collaboratively with AI-powered analysis.

## Features

### 1. **User Authentication**
- Sign up and login system with secure password requirements
- Per-user data isolation - each user has their own message list
- Session management with automatic logout

### 2. **Message Management**
- Paste customer messages and automatically save them
- Each message is analyzed with AI to extract:
  - **Short title** (5-10 words)
  - **Key points** (2-4 bullet points under 15 words each)
  - **Sentiment analysis** (Positive, Negative, or Neutral)

### 3. **Message Handoff**
- Share specific messages with teammates by username
- Handoff recipients can see only the shared message
- Messages show who created them and who they're assigned to

### 4. **Shared Inbox View**
- See all messages you created (My Messages)
- See all messages shared with you (Assigned to Me)
- Sentiment-colored badges for quick scanning
- Click any message to view full details and handoff options

## Tech Stack

- **Framework**: Jac 0.39
- **Frontend**: React + React Router
- **Backend**: Jac server functions with graph persistence
- **AI Analysis**: OpenAI GPT-4o-mini via byLLM
- **Data**: Jac graph nodes for messages, persisted per user

## Project Structure

```
├── main.jac                    # App entry point
├── store.jac                   # Data model (Message, Sentiment enums)
├── server.jac                  # Server functions with AI analysis
├── pages/
│   ├── layout.jac             # Header with nav and logout
│   ├── login.jac              # Sign up / Log in page
│   └── (auth)/
│       ├── index.jac          # Inbox with message lists
│       └── message/[id].jac   # Message detail view
```

## How It Works

### 1. Sign Up & Login
- Create a new account with username and password
- Login is required to access your inbox
- Authentication is handled by Jac's built-in user system

### 2. Add a Message
1. Navigate to the inbox (/)
2. Paste a customer message in the textarea
3. Click "Save Message"
4. The message is sent to GPT-4o-mini for analysis
5. Title, key points, and sentiment are extracted and saved
6. Message appears in "My Messages" section

### 3. View Your Messages
- **My Messages**: All messages you've created
- Each message shows:
  - Title (AI-generated)
  - Sentiment with color badge (green/red/blue)
  - Assignment status if shared

### 4. Share with a Teammate
1. Click on any message to view details
2. Scroll to "Hand off to Teammate" section
3. Enter teammate's username
4. Click "Share"
5. Message is now visible to that teammate in their "Assigned to Me"

## Running the App

```bash
# Install dependencies (npm packages already installed)
# From the project directory:

# Check the code
jac check .

# Build the app
jac build

# Run the app
jac run main.jac

# App available at http://localhost:8003/
```

## AI Analysis Example

**Input Message:**
> "Your product stopped working after 3 days. This is really disappointing! I need a replacement ASAP."

**AI Analysis Output:**
- **Title**: "Product failure after 3 days"
- **Key Points**:
  - Product stopped working after 3 days of use
  - Customer is disappointed and urgent
  - Requesting replacement
- **Sentiment**: Negative (red badge)

## API Endpoints (Server Functions)

All endpoints require authentication (`:protect` decorator):

- `POST /function/add_message` - Save and analyze a customer message
- `POST /function/list_my_messages` - Get all messages created by current user
- `POST /function/share_message` - Handoff a message to another user
- `POST /function/ListAssignedMessages` - Get messages shared with current user (walker)

## Data Model

**Message Node**:
- `text` - Original customer message
- `title` - AI-generated title
- `key_points` - List of key points extracted by AI
- `sentiment` - Sentiment enum (POSITIVE/NEGATIVE/NEUTRAL)
- `created_by` - Username who created the message
- `assigned_to` - Username the message is shared with (optional)

**Sentiment Enum**: POSITIVE, NEGATIVE, NEUTRAL

## Development

The app uses Jac's file-based routing:
- Pages in `pages/` automatically become routes
- `(auth)` folder enforces login requirement
- `[id]` creates dynamic routes with parameters

Jac's graph persistence means:
- Messages linked to `root` persist across server restarts
- Each user's `root` contains only their messages
- Shared messages are referenced by the `assigned_to` field
