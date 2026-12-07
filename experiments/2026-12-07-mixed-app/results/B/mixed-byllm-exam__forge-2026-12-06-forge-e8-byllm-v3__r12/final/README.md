# Team Inbox - Shared Customer Message Management

A Jac web app that lets your team manage customer messages with AI-powered analysis. Each team member has their own login, can paste in customer messages, get instant AI-powered insights (title, key points, sentiment), and hand off messages to teammates.

## Features

✅ **User Authentication**: Sign up and log in securely. Each user has their own message inbox.

✅ **AI Message Analysis**: When you paste a customer message, the app automatically:
  - Generates a short title (5 words or fewer)
  - Extracts three key points
  - Detects customer sentiment (positive, negative, or neutral)

✅ **Message Management**: View all your received messages with their analyzed summaries

✅ **Teammate Handoff**: Hand off specific messages to teammates by typing their username - they can then access that message in their own inbox

## Running the App

### Start the server:
```bash
jac run main.jac
```

The app will be available at `http://localhost:8000`

### Stop the server:
Press `Ctrl+C` or run:
```bash
pkill -f "jac-real"
```

## Usage

### 1. Sign Up / Log In
- Visit http://localhost:8000/login
- Enter a username and password (password must be 8+ characters)
- Click "Sign up" to create a new account or "Log in" if you already have one

### 2. Add a Customer Message
- Paste the customer's message into the text area
- Click "Save to inbox"
- Wait for the AI to analyze the message
- The message will appear in your inbox with:
  - **Title**: A short summary of the message topic
  - **Sentiment**: Color-coded (positive/negative/neutral)
  - **Key points**: Three main details from the message

### 3. Hand Off to a Teammate
- Click "Hand off to teammate →" on any message
- Enter your teammate's username
- Click "Hand off"
- The message will be marked as handed off and they'll see it their inbox

## Technical Details

### Architecture
- **Server** (`store.jac`): 
  - Message nodes store customer messages with AI-analyzed content
  - Protected functions handle per-user data
  - OpenAI integration (gpt-4o-mini) for message analysis
  
- **Client** (Jac JSX):
  - Login page with sign-up and log-in forms
  - Protected dashboard (redirects to login if not authenticated)
  - Real-time message display with sentiment indicators

### Data Storage
- Each user's messages are stored under their own root in the Jac graph
- Messages include: original text, generated title, key points, sentiment, and handoff recipient
- All data persists across sessions

### AI Integration
- Uses OpenAI-compatible API endpoint with `gpt-4o-mini` model
- Analyzes sentiment using enum (POSITIVE, NEGATIVE, NEUTRAL)
- Runs synchronously on the server for data consistency

## Sentiment Colors
- 🟢 **Positive**: Customer is satisfied or happy
- 🔴 **Negative**: Customer is frustrated or upset  
- ⚪ **Neutral**: Customer is factual or emotionally neutral

## Example Workflow

1. **Alice** receives a customer complaint and signs up
2. Alice pastes: "I've been waiting 3 hours for support. Very frustrated!"
3. AI analysis shows:
   - Title: "Long support wait causing frustration"
   - Sentiment: **Negative**
   - Key points: (1) Long wait time, (2) Customer frustrated, (3) Issue unresolved
4. Alice hands off the message to **Bob** (a team lead)
5. Bob receives the handoff notification and can review the pre-analyzed message

## Troubleshooting

**"Message failed to add"**: 
- Check that the message text is not empty
- Ensure your internet connection works (for OpenAI API calls)
- Check the server logs for errors

**"Hand off failed"**:
- Make sure you typed the teammate's username correctly
- The teammate must exist and have an account

**Can't see handed-off messages**:
- Currently, handed-off messages are marked on the sender's side
- The handoff system marks messages as "Handed to: [username]" for tracking
