# Guest Message Triage App

A Jac web app for property managers to quickly triage guest messages using AI.

## Features

- **User Authentication**: Sign up and log in with per-user data isolation
- **Message Analysis**: Paste guest messages to get AI-powered summaries
- **Triage Results**: 
  - Short, actionable title
  - 3 key bullet points
  - Sentiment analysis (positive/negative/neutral)
- **Message Log**: View and manage all triaged messages with original text available

## How to Run

```bash
jac check .              # Verify syntax
jac build              # Build the app
jac run main.jac       # Start the server on http://localhost:8000/
```

## Project Structure

- `store.jac` - Server backend with AI triage, database models, and protected API endpoints
- `main.jac` - App router with page imports
- `pages/layout.jac` - Main header and navigation layout
- `pages/login.jac` - Sign-up and login page
- `pages/(auth)/index.jac` - Main app page (requires login) with message input and log

## How It Works

1. **Sign Up/Login**: Create a free account with an 8+ character password
2. **Paste Message**: Paste a guest message in the text area
3. **Analyze**: Click the Analyze button - the AI processes the message
4. **View Results**: See the generated title, key points, and sentiment immediately
5. **Review Log**: All your triaged messages are saved and displayed below

## Technical Details

- Uses OpenAI-compatible API (`gpt-4o-mini` model)
- Each user's data is isolated to their own root node in the graph
- Messages are linked to user's root and kept in insertion order
- Sentiment is converted from enum to lowercase string before sending to client
- Per-user authentication using Jac's built-in `jacSignup`/`jacLogin` functions
