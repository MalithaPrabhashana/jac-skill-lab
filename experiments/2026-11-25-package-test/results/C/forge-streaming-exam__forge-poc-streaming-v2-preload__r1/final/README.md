# Study Helper - Streaming AI Q&A App

A full-stack Jac web application that lets you ask questions and watch the answers stream in real-time, like ChatGPT. Each user only sees their own questions.

## Features

✨ **Real-time Streaming** - Answers appear word-by-word as they're generated  
⏹️ **Stop Button** - Halt streaming anytime and keep what's on screen  
📚 **Question History** - View and revisit all your previous Q&As  
🔐 **Per-User Data** - Each person only sees their own questions (login required)  
🚀 **OpenAI-compatible API** - Uses gpt-4o-mini model

## Running the App

```bash
# Start the server
jac run main.jac

# Then open in browser
# http://localhost:8000
```

The app will be served on **http://localhost:8000**.

## How to Use

1. **Sign up** - Create an account with username and password (8+ characters)
2. **Ask a question** - Type anything in the textarea and click **Ask**
3. **Watch it stream** - The AI's answer appears word-by-word in real-time
4. **Stop if needed** - Click **Stop** to halt streaming (keeps partial answers)
5. **Review history** - Your previous questions appear in the left panel
6. **Reopen Q&As** - Click any question to view or delete it

## Configuration

The app uses these environment variables:

- `OPENAI_API_KEY` - API key for the LLM (default: reads from env)
- `OPENAI_API_BASE` - API endpoint (default: `https://api.openai.com/v1`)

They're already set in your environment for the sandbox.

## Architecture

**Server-side (store.jac):**
- `create_question(text)` - Creates a question node and returns its ID
- `stream_answer(question_id)` - Streams the answer via SSE
- `save_answer(question_id, answer)` - Saves the full accumulated answer
- `list_questions()` - Returns all user's questions
- `delete_question(question_id)` - Removes a question

**Client-side (main.jac):**
- Login/signup flow with authentication
- Real-time SSE streaming with fetch API and TextDecoder
- Question management UI with React components

## Technical Details

- **Login** - Each user gets their own `root` node for per-user data isolation
- **Streaming** - Server yields words with 50ms delay; client reads SSE stream
- **Storage** - Questions persist in Jac's graph database (`.jac/data` folder)
- **State** - `streaming` flag prevents double-submissions; Stop button sets it to False

## Files

- `store.jac` - Server functions and graph nodes
- `main.jac` - Client UI and streaming logic
- `jac.toml` - Project configuration
