# Message Triage Manager

A web app for short-term rental hosts to quickly analyze guest messages and keep organized logs.

## Features

- **AI-powered message analysis** - Paste guest messages and get instant analysis with:
  - Short, specific title of the main topic
  - Three key points/issues from the message
  - Guest sentiment (positive, negative, or neutral)

- **User authentication** - Sign up and log in to keep your messages private
- **Message log** - Browse all analyzed messages with ability to delete
- **Persistent storage** - Messages are saved and persist between sessions

## Getting Started

### Starting the Server

```bash
jac run main.jac
```

The app will be available at `http://localhost:8000/`

### How to Use

1. **Sign up** - Create an account with a username and password (8+ characters)
2. **Log in** - Use your credentials to access your message log
3. **Analyze messages** - Paste a guest message and click "Analyze Message"
4. **View results** - See the AI analysis with title, key points, and sentiment
5. **Review history** - Browse your message log and delete messages as needed

## Architecture

- **store.jac** - Server module with LLM integration and database functions
  - `triage_message()` - Calls gpt-4o-mini to analyze messages
  - `add_message()` - Creates and stores analyzed messages (authenticated)
  - `list_messages()` - Retrieves user's messages (authenticated)
  - `delete_message()` - Removes a message (authenticated)

- **pages/login.jac** - Public login/signup page
- **pages/(auth)/index.jac** - Protected home page with analysis form and log
- **pages/layout.jac** - Shared layout wrapper with logout button

## Technical Details

- Built with Jac 0.39 web app framework
- React for frontend with routing
- Per-user data isolation through authentication
- LLM integration with OpenAI-compatible API
- Automatic enum-to-string conversion for JSON serialization

## Stopping the Server

```bash
pkill -f "jac run"
```

## Notes

- Each user only sees their own messages (enforced by `:protect` decorator)
- Messages are linked to the user's root node and persist in `.jac/data`
- The LLM model uses `gpt-4o-mini` with temperature=0.2 for consistency
- Passwords must be 8+ characters and not on the common passwords list
