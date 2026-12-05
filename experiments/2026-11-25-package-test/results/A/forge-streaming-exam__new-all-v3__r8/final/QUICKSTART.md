# Study Helper - Quick Start Guide

Your study helper app is running at **http://localhost:8000**

## Features

✅ **User Authentication**
- Sign up with a username and password (8+ characters)
- Log in to access your questions
- Each user sees only their own data

✅ **Ask Questions**
- Type any question in the textarea
- Click "Ask" to submit
- Your question is saved to your history

✅ **Real-time Streaming Responses**
- Responses appear character-by-character as they come in
- See a blinking cursor while the AI is thinking
- Stop button available to pause the stream

✅ **Question History**
- Left sidebar shows all your previous questions
- Click any question to view its full answer again
- Answers persist across sessions

✅ **Per-User Data**
- Complete data isolation - no cross-user access
- All questions and answers stored securely
- Browse your history anytime

## How to Use

1. **Sign Up / Log In**
   - Visit http://localhost:8000
   - Create an account or log in with existing credentials
   - Password must be at least 8 characters

2. **Ask a Question**
   - Type your question in the text area
   - Click "Ask" button
   - Wait for the response to stream in
   - You can click "Stop" to halt the stream if it's rambling

3. **Review Past Questions**
   - Look at the left sidebar for your question history
   - Click any previous question to re-read its answer
   - Click "Close" to return to the form

4. **Log Out**
   - Click "Log out" button in the top right
   - You'll be returned to the login page

## Technical Stack

- **Frontend**: Jac/React with real-time UI updates
- **Backend**: Jac web app server with per-user authentication
- **Storage**: Graph-based database (auto-persisting per user)
- **AI**: OpenAI-compatible API (gpt-4o-mini model)

## Architecture

```
Login/Signup → Authenticated Session → Question History
                                       ↓
                                    Ask Question
                                       ↓
                              Streaming Response
                                       ↓
                              Save to User's Graph
```

Each user's questions and answers are stored as nodes in a graph structure linked to their user root, ensuring complete data privacy and isolation.

## Tips

- Your questions are automatically saved when created
- Responses stream in real-time for immediate feedback
- The Stop button preserves whatever has streamed so far
- You can re-read any previous question-answer pair anytime
- All data is private to your account
