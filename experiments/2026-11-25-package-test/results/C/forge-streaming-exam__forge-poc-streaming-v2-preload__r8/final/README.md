# Study Helper - LLM-Powered Q&A Web App

A personal study assistant built with Jac that lets you ask questions and get AI-generated answers. Each user sees only their own questions and answers.

## Features

- **Per-User Isolation**: Login required; each user has their own question history
- **LLM Integration**: Uses gpt-4o-mini to generate answers (no internet required - local API key)
- **Persistent Storage**: Questions and answers are stored and survive page reloads
- **Clean UI**: Markdown-ready interface showing current and past questions

## Running the App

```bash
jac check .          # Verify syntax
jac build            # Compile
jac run main.jac     # Start server at http://localhost:8000
```

## Project Structure

**Server (store.jac):**
- `Question` node with text and answer fields
- `:protect` functions for authenticated endpoints only
- `add_question(text)` - Create a new question
- `generate_and_save_answer(id, text)` - Generate answer via LLM and save it
- `list_questions()` - Get all questions for logged-in user
- `get_question(id)` - Retrieve a specific question

**Pages:**
- `pages/layout.jac` - Shell layout with logout button
- `pages/login.jac` - Sign up / Log in page (8+ char passwords required)
- `pages/(auth)/index.jac` - Main page (requires login)
  - Question textarea
  - Ask button with "Thinking..." status while generating
  - Current answer display
  - Full question history below

## How It Works

1. **Sign Up**: Create account with username and 8+ character password
2. **Ask a Question**: Type in the textarea and click "Ask"
3. **Wait for Answer**: The page shows "Thinking..." while the LLM generates a response
4. **View Answer**: The full answer appears below the input
5. **Question History**: All past questions appear in the history section
6. **Return Later**: Log back in anytime to see your questions again

## Per-User Data

The `:protect` decorator on all server functions ensures:
- Authentication is required (anonymous requests get 401)
- `root` refers to each user's own root node
- Questions are isolated per user - users cannot see other users' data

## LLM Configuration

The app uses `Model(model_name="gpt-4o-mini")` with an OpenAI-compatible API endpoint. Set the following environment variable:

```bash
export ANTHROPIC_API_KEY=<your-key>
```

The local environment has this pre-configured.
