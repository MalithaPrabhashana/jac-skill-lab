# Feedback Analyzer

A per-user feedback analysis app built with Jac. Customers can paste in email/text feedback and get back AI-generated:
- Short subject lines
- Main points raised
- Overall sentiment (positive/negative/neutral)

## Features

- **User Authentication**: Sign up and login with password validation
- **Per-User Data**: Each user sees only their own feedback history  
- **AI Analysis**: Uses OpenAI's gpt-4o-mini to analyze feedback
- **Sentiment Classification**: Automatically tags feedback as POSITIVE, NEGATIVE, or NEUTRAL
- **Feedback Log**: Running history of all submitted feedback with ability to delete entries

## Running the App

```bash
jac check .
jac build
jac run main.jac
# Server runs on http://localhost:8000
```

## Project Structure

- **store.jac** - Backend data models and AI analysis logic
  - `Feedback` node: stores feedback and analysis results
  - `Analysis` object: holds structured analysis output
  - `add_feedback()`: analyzes feedback using LLM and stores it
  - `list_feedback()`: returns user's feedback history
  - `remove_feedback()`: deletes a feedback entry

- **main.jac** - App wrapper and imports

- **pages/layout.jac** - Main layout with logout button

- **pages/login.jac** - Sign up/login page

- **pages/(auth)/index.jac** - Authenticated feedback page
  - Form to submit customer feedback
  - Real-time AI analysis
  - Color-coded sentiment badges
  - Full feedback log with key points

## How It Works

1. User signs up with username and password (8+ chars, non-common)
2. After login, user sees the feedback submission form
3. User pastes in customer email/text message
4. App sends feedback to gpt-4o-mini which extracts:
   - Subject line (brief summary)
   - Key points (main issues/compliments)
   - Sentiment classification
5. Analysis results are stored in user's personal graph node
6. Full history is displayed in the feedback log
7. User can delete entries or submit more feedback

## Notes

- All feedback data is per-user (stored under user's root node)
- Uses OpenAI-compatible API with gpt-4o-mini model
- UI shows sentiment with color-coded badges (green/red/blue)
- Responsive design works on desktop and mobile
