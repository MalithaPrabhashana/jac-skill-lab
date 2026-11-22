# Linked Notes App 📝

A full-featured notes application built in Jac with authentication, note linking, graph traversal, and AI-powered features.

## ✨ Features

### Core Features
- **User Authentication**: Sign up and login system with secure password handling
- **Note Management**: Create, read, update, and delete notes
- **Note Linking**: Link notes together to create a knowledge graph
- **Graph Traversal**: Automatically discover related notes through connections (up to 2 levels deep)

### AI Features (GPT-4o Mini)
- **Note Summarization**: AI-powered summaries of your notes with key points extracted
- **Question Answering**: Ask questions about your notes and get intelligent answers with confidence ratings

## 🏗️ Architecture

### Server (Backend)
- `store/models.jac` - Graph data model (Note nodes, NoteLink edges)
- `store/notes.jac` - CRUD operations for notes and links
- `store/graph.jac` - Graph traversal to find related notes
- `store/ai.jac` - AI features using `by llm` with gpt-4o-mini

### Client (Frontend)
- `pages/login.jac` - Authentication page
- `pages/layout.jac` - Main layout with navigation
- `pages/(auth)/index.jac` - Notes list view (requires login)
- `pages/(auth)/notes/[id].jac` - Note detail view with AI tools and linking

## 🚀 Running the App

The app is configured to run with:
```bash
jac run main.jac
```

The app serves:
- **Frontend**: http://localhost:8000/
- **API**: http://localhost:8001/

## 📋 Usage Workflow

1. **Sign Up/Login**: Create an account or log in with existing credentials
2. **Create Notes**: Write notes with title and content
3. **Link Notes**: Open a note and link it to other notes (use the note ID)
4. **View Relationships**: See related notes discovered through the note graph
5. **Use AI Tools**:
   - Click "Summarize Note" to get an AI summary with key points
   - Ask questions about the note content in the Q&A section

## 🔗 Note Linking Example

1. Create Note A: "Introduction to Machine Learning"
2. Create Note B: "Neural Networks Basics"
3. Create Note C: "Deep Learning Applications"
4. Link A → B with description "foundational concepts"
5. Link B → C with description "advanced topics"
6. When viewing Note A, Related Notes shows B and C

## 🤖 AI Integration

The app uses OpenAI-compatible API (gpt-4o-mini) for:
- **Summarize**: Condenses note content into 1-2 sentences + 3 key points
- **Ask**: Answers questions with confidence ratings (high/medium/low)

The API configuration uses environment variables:
- `OPENAI_API_KEY` - API key for authentication
- `OPENAI_API_BASE` - API endpoint (defaults to localhost:8000)

## 📦 Project Structure

```
work/
├── main.jac                    # App entry point
├── store/
│   ├── models.jac            # Data model
│   ├── notes.jac             # CRUD operations
│   ├── graph.jac             # Graph traversal
│   └── ai.jac                # AI features
├── pages/
│   ├── layout.jac            # Main layout
│   ├── login.jac             # Login page
│   └── (auth)/
│       ├── index.jac         # Notes list
│       └── notes/[id].jac    # Note detail
├── jac.toml                   # Project config
└── dist/                      # Built app
```

## 🛠️ Technical Details

### Authentication
- Uses Jac's built-in authentication system
- Session-based with per-user data isolation
- Password requirements: 8+ characters, no common passwords

### Database
- Graph-based using Jac nodes and edges
- Notes persist at `root` node level
- User data isolated using `:protect` decorators
- Automatic data persistence across sessions

### Note Relationships
- Notes are connected via typed `NoteLink` edges
- Supports graph traversal up to 2 levels deep
- Walker pattern for efficient graph exploration

## 📝 Notes

- Edge deletion for unlinking is currently a placeholder (returns false)
- UI supports creating links with optional descriptions
- AI features require valid OpenAI API key in environment
- Full-text search not yet implemented
