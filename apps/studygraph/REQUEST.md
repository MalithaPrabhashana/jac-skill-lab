# StudyGraph: the build request

The text is the cost experiment's request, unchanged (copied 2026-12-13). Only the neojac arm is used here.

| {FIRST_LINE} | {SETUP_LINE} |
|---|---|
| I want to build StudyGraph, an AI study companion web app using neojac. https://github.com/jaseci-labs/neojac | Download the neojac <version> binary (release v<version>, not a newer one) and build it here: <folder> |

## Text

```
{FIRST_LINE}

What it does:
Students upload their lecture notes (PDF, text, or photos of handwritten notes or a whiteboard). The app reads them, pulls out the key concepts, and links them into a knowledge graph. It then quizzes the student on their weak spots using spaced repetition, and has a tutor chat that answers questions using only the student's own notes.

Features:

1. Accounts and courses
   - Sign up, log in, log out
   - Each user can create several courses (for example "Biology 101")
   - Every course holds its own notes, concepts and quiz history

2. Upload and process notes
   - Upload PDF, plain text, or images into a course
   - Show processing progress while the notes are read
   - AI extracts the concepts, each with a name, a short definition, a difficulty (easy/medium/hard) and the note it came from
   - AI finds how concepts relate ("prerequisite of", "part of", "related to") and saves those links
   - Merge duplicate concepts across notes instead of creating copies

3. Concept map
   - Interactive graph view of every concept in a course
   - Click a concept to see its definition, linked concepts, source notes and mastery score
   - Color each concept by mastery (red = weak, yellow = learning, green = strong)
   - Button to ask the AI to suggest missing links

4. Quizzes
   - "Start quiz" picks 10 concepts that are due for review, weakest first
   - AI writes a mix of multiple-choice and short-answer questions based only on the uploaded notes
   - AI grades short answers, explains what was right or missing, and gives a score from 0 to 1
   - Update each concept's mastery score and next review date with a simple spaced repetition rule
   - Show a results screen at the end with the concepts to review next

5. Tutor chat
   - Chat panel inside each course
   - Answers are grounded only in the student's notes and concepts, and cite which note each answer used
   - If the notes do not cover a question, say so instead of guessing
   - Stream answers as they are written
   - Keep the chat history for each course

6. Progress dashboard
   - Mastery per concept and per course
   - Study streak and quizzes taken over time (chart)
   - AI-written weekly summary: strong areas, weak areas, and what to study next

Design:
- Clean, modern, responsive layout that also works on mobile
- Sidebar listing courses; main area with tabs: Notes, Concept Map, Quiz, Tutor, Progress
- Light and dark mode
- Friendly empty states (for example "Upload your first notes to get started")
- Loading and error states for every AI action

Rules:
- Users can only ever see their own courses and data
- Save everything, so a page reload never loses notes, concepts, quiz results or chat
- Handle AI failures gracefully with a clear message and a retry button

Build it step by step, in this order, and make sure each step works before moving on:
1. Accounts, courses, and uploading notes
2. Concept extraction and the concept map
3. Quizzes with grading and spaced repetition
4. Tutor chat
5. Progress dashboard and image note support

{SETUP_LINE}

For the app's own AI features, use the OpenAI key in ~/Work/testing-apps/.env (OPENAI_API_KEY). Do not use the other keys in that file.

Do not use previously available data. Start with an empty context.
```
