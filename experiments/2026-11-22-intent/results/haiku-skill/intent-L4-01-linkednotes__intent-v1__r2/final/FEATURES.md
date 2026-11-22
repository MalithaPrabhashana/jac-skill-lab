# Linked Notes App - Feature Guide

Your notes app is now running at **http://localhost:8000**

## 🎯 What You Can Do

### 1. Sign Up & Log In
- Create a new account with username and password (8+ characters, non-common password)
- Log in with your credentials
- Each user has completely isolated, private data

### 2. Create & Edit Notes
**Create a Note:**
- Click "Add Note" button
- Enter title and content
- Click "Add Note" to save

**Edit a Note:**
- Click on any note in the list
- Click "Edit" button on the note
- Modify title or content
- Click "Save" to update

**Delete a Note:**
- Open a note
- Click the red "Delete" button
- Note is permanently removed

### 3. Link Notes Together
**Create a Link:**
1. Open a note
2. Scroll to "🔗 Linked Notes" section
3. Enter the **Note ID** of another note
4. (Optional) Add a description like "relates to", "builds on", etc.
5. Click "Create Link"

**Find Note IDs:**
- Each note in the list has a unique ID (shown in browser dev tools or hover effects)
- Use these IDs to create links between notes

**Example Workflow:**
```
Note 1: "Photosynthesis"
Note 2: "Plant Biology"
Note 3: "Cellular Respiration"

Links:
- Photosynthesis → Plant Biology ("biological process")
- Photosynthesis → Cellular Respiration ("opposite process")
- Plant Biology → Cellular Respiration ("related topics")
```

### 4. Discover Related Notes
When you open a note, the app automatically shows:
- **Linked Notes**: Notes directly linked to this one
- **Related Notes**: Notes connected through up to 2 levels of links

**Example:**
```
If you're viewing Note 1, you see:
- Direct links: Note 2 (linked)
- Related: Note 3 (linked through Note 2)
```

### 5. 🤖 AI-Powered Features

#### Summarize a Note
1. Open any note
2. Click "Summarize Note" button
3. Wait for AI to process
4. View:
   - **Summary**: 1-2 sentence overview
   - **Key Points**: 3 main takeaways

#### Ask Questions About a Note
1. Open any note
2. Enter a question in the "Ask a question about this note" box
3. Click "Ask"
4. View:
   - **Answer**: Direct answer to your question
   - **Confidence**: How sure the AI is (high/medium/low)

**Example Questions:**
- "What is the main topic of this note?"
- "Summarize the key arguments"
- "What are the prerequisites?"
- "How does this relate to X?"

## 💾 Data & Persistence

- All your notes and links are saved automatically
- Data persists between sessions
- Each user's data is completely private
- Graph is stored in Jac's native format

## 🔐 Security

- Passwords are securely hashed
- Session-based authentication
- No data leaks between users
- Protected endpoints ensure only your data is accessible

## 📊 Graph Example

```
My Knowledge Graph:

[Intro to AI] ───── [Machine Learning]
      │                     │
      └───→ [Deep Learning] ←─┘
              │
              └───→ [Neural Networks]

Connections allow discovering:
- Direct: What's linked from here?
- 2-hop: What's related through 1 connection?
```

## ⚡ Tips & Tricks

1. **Keep titles descriptive** - They appear in search/list views
2. **Use link descriptions** - Explain why notes are connected
3. **Create multiple links** - A note can link to many other notes
4. **Use AI to understand notes** - Summarize to get quick overviews
5. **Ask specific questions** - Better questions = better answers

## 🚀 Try This Now

1. Sign up with a test account (e.g., `testuser` / `Test12345`)
2. Create 3 notes:
   - "Introduction to Graphs"
   - "Graph Traversal Algorithms"
   - "Real-world Graph Applications"
3. Link them: Note 1 → Note 2 → Note 3
4. Summarize Note 1 to see AI in action
5. Ask "What are the main topics?" in Note 2

## 🤔 Common Questions

**Q: How do I find a note's ID?**
A: Right-click on a note and inspect the element, or look for the unique identifier in the UI.

**Q: Can I delete links between notes?**
A: Link deletion is in development. For now, you can remove all links by deleting and recreating notes.

**Q: Does the AI learn from my notes?**
A: No, the AI reads your notes to answer questions but doesn't store or learn from them.

**Q: Can I share notes with other users?**
A: Not yet - each user has private notes. This is a future feature.

**Q: How deep can I traverse the graph?**
A: Related notes show connections up to 2 levels deep to keep results focused.

**Q: What if I delete a note with links?**
A: The note is deleted, and all links from/to it are removed automatically.

---

**Server Ready!** Visit http://localhost:8000 to start using your notes app.
