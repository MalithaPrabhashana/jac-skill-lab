# Quick Start Guide

## Start the App

```bash
cd /private/tmp/jac-skill-lab/runs/2026-11-25-package-test/C/forge-streaming-exam__forge-poc-streaming-v2-preload__r1/work
jac run main.jac
```

The app will start on **http://localhost:8000**

## Usage in Browser

### 1. Sign Up
- Open http://localhost:8000 in your browser
- Enter a username (e.g., "student1")
- Enter a password (8+ characters, e.g., "MyPassword2024!")
- Click **Sign up**
- You'll be automatically logged in

### 2. Ask Questions
- Type your question in the textarea (e.g., "Explain quantum computing")
- Click **Ask**
- Watch the answer stream in real-time, word by word
- The model will generate a response from gpt-4o-mini

### 3. Stop Streaming
- If the response is too long, click **Stop** at any time
- The partial answer will be saved and shown
- You won't lose what's already on screen

### 4. View History
- Your previous questions appear in the **Previous Questions** section
- Click any question to view/reopen it
- Each person only sees their own questions (login required)

### 5. Manage Questions
- Click a previous question to open it in the detail view
- Click **Delete** to remove it from your history
- Click **Close** to go back to the question list

## What's Happening Behind the Scenes

### Streaming Response
1. You ask a question
2. Server calls the OpenAI API (gpt-4o-mini)
3. Response is split into words with 50ms delays between each
4. Browser reads the SSE stream and renders each word
5. Answer is accumulated and saved when complete

### Per-User Data
- Login creates a secure session
- Your questions are linked to your user's `root` node
- Each user has complete data isolation
- Previous sessions are remembered across browser closes

### Real-time Updates
- Use the browser's DevTools Network tab to see the streaming response
- Each `data: "word "` line is a SSE frame
- The connection stays open until `event: end`

## Testing the API (Advanced)

The server provides these REST endpoints:

```bash
# Create a question (requires auth)
POST /function/create_question
{"text": "Your question"}

# Stream an answer (requires auth)
POST /function/stream_answer
{"question_id": "<id>"}

# Save a full answer (requires auth)
POST /function/save_answer
{"question_id": "<id>", "answer": "Full answer text"}

# List all questions (requires auth)
POST /function/list_questions

# Delete a question (requires auth)
POST /function/delete_question
{"question_id": "<id>"}
```

## Troubleshooting

**"API Error: OPENAI_API_KEY not set"**
- The environment variable `OPENAI_API_KEY` needs to be set
- It's already configured in your environment for the sandbox

**"Login failed"**
- Password must be 8+ characters
- Username must be unique (create a new one if the user exists)

**Streaming doesn't start**
- Check DevTools Network tab for `/function/stream_answer` request
- Look for a 200 response with `Content-Type: text/event-stream`

**Questions don't save**
- The page may have an error - check browser console (F12)
- Try logging out and back in to refresh the session

## Files Overview

```
store.jac          → Server functions and graph nodes
main.jac           → Client UI and streaming logic  
test_core.jac      → Tests for core functionality
jac.toml          → Project configuration
README.md         → Full documentation
QUICKSTART.md     → This file
```

## Architecture

**Technology Stack:**
- **Frontend:** React 19 + Jac JSX (Vite dev server)
- **Backend:** Jac graph database with SSE streaming
- **Auth:** Built-in Jac user authentication
- **LLM:** OpenAI-compatible API (gpt-4o-mini)

**Key Design Decisions:**
- Streaming via SSE (Server-Sent Events) for real-time responses
- Stop button uses `streaming` flag without clearing accumulated text
- Per-user data via `:protect` decorators on server functions
- Questions persist across sessions in graph database
