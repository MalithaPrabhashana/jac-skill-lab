# Briefly - Text Summarizer App

A Jac web app that summarizes long text blocks (emails, articles, meeting notes) with AI-powered analysis.

## Features

- **User Accounts**: Create an account with login/logout - only see your own summaries
- **Smart Summarization**: Paste any text to get:
  - A concise title (5-10 words)
  - 3-5 key points extracted from the text
  - Overall sentiment (positive, negative, or neutral)
- **Persistent Storage**: All summaries are saved to your personal graph and persist across sessions
- **Easy Management**: View all your summaries and delete ones you don't need

## Setup

The app uses an OpenAI-compatible API for text analysis. Configuration is already set up in your environment:

- **API Key**: `OPENAI_API_KEY` (set to `sandbox`)
- **API Base**: `OPENAI_API_BASE` (set to `http://jsl-llm:8080/v1`)
- **Model**: `gpt-4o-mini` (for fast, cost-effective summarization)

## Running the App

The dev server is already running! Access it at:
- **App**: http://localhost:8003/ (or the port shown in the logs)
- **API**: http://localhost:8002/

To restart the server:
```bash
pkill -f "jac run"
jac run main.jac > /tmp/serve.log 2>&1 &
```

To rebuild and restart:
```bash
jac check . && jac build && jac run main.jac
```

## How to Use

1. **Sign Up**: Create a new account with a username and password (password must be 8+ characters)
2. **Log In**: Sign in with your credentials
3. **Paste Text**: Paste an email, article, or any text into the textarea
4. **Get Summary**: Click "Summarize" and wait for the AI to analyze it
5. **View Results**: See the generated title, key points, and sentiment
6. **Manage**: Delete summaries you no longer need

## Architecture

- **Frontend**: React with Vite + Jac JSX components
- **Backend**: Jac graph database with per-user data storage
- **Authentication**: Built-in Jac auth system (login-required pages)
- **API**: OpenAI-compatible chat completions endpoint

### Project Structure

```
store.jac              - Server module with Summary node and API functions
main.jac              - App entry point with routing setup
pages/
  layout.jac          - Header with logout button
  login.jac           - Sign up / Log in page
  (auth)/
    index.jac         - Main app (requires login)
```

## API Functions

**Protected endpoints** (require authentication):

- `add_summary(text: str) -> Summary | None` - Analyze text and create a summary
- `list_summaries() -> list[Summary]` - Get all summaries for the logged-in user
- `delete_summary(id: str) -> bool` - Delete a specific summary

## Data Model

Each `Summary` node stores:
- `original_text: str` - The input text that was summarized
- `title: str` - Generated title
- `key_points: list[str]` - 3-5 extracted key points
- `sentiment: str` - One of: "positive", "negative", "neutral"

User data is isolated: each user only sees summaries linked to their own root node.

## Next Steps

- Try creating an account and summarizing some text
- Delete summaries and verify they're gone
- Log out and log in as a different user to verify data isolation
- Modify the LLM prompt in `store.jac` to customize how summaries are generated
