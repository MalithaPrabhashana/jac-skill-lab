# StudyGraph quality checklist

The same checklist is run against every build, in a browser, by someone who has not seen the code.
Each item is pass or fail. Use the same test notes every time (see the end).

## 1. Accounts and courses

1. A new user can sign up, log out, and log in again.
2. The user can create two courses, and each shows in the sidebar.
3. Notes added to one course do not appear in the other course.
4. A second user sees none of the first user's courses or notes.

## 2. Uploading notes

5. A plain text note can be uploaded and appears in the course.
6. A PDF note can be uploaded and its text is read.
7. A photo of handwritten notes can be uploaded and its text is read.
8. Progress is shown while a note is being processed.
9. After processing, the note lists concepts, each with a name, a short definition and a difficulty.
10. Uploading a second note that repeats a concept does not create a second copy of that concept.

## 3. Concept map

11. The concept map shows the course's concepts as a graph with links between them.
12. Clicking a concept shows its definition, its linked concepts, its source note and its mastery.
13. Concepts are colored by mastery (red, yellow, green).
14. "Suggest missing links" returns suggestions, and accepting one adds the link.

## 4. Quizzes

15. "Start quiz" gives questions about the uploaded notes, with both multiple-choice and short-answer.
16. A wrong multiple-choice answer is marked wrong and the right answer is shown.
17. A short answer gets a score and an explanation of what was right or missing.
18. A results screen appears at the end and lists concepts to review next.
19. After the quiz, the mastery of the quizzed concepts has changed.

## 5. Tutor chat

20. A question the notes cover gets an answer that names the note it used.
21. A question the notes do not cover gets "your notes do not cover this", not a guess.
22. The answer appears piece by piece while it is written, not all at once.
23. The chat history is still there after a page reload.

## 6. Progress

24. The progress tab shows mastery per concept and for the course.
25. It shows the study streak and a chart of quizzes over time.
26. It shows an AI-written weekly summary with strong areas, weak areas and what to study next.

## 7. Rules and design

27. After a page reload, notes, concepts, quiz results and chat are all still there.
28. Dark mode and light mode both work.
29. The layout is usable at phone width (390 px).
30. A course with no notes shows a friendly empty state.
31. When an AI action fails, a clear message and a Retry button appear, and Retry works.

## Score

Items passed out of 31. Report the failed items by number.

## Test notes (the same for every build)

- `cells.txt`: a short text note on the cell (nucleus, ribosome, mitochondria).
- `energy.pdf`: a one-page PDF on cellular respiration that also mentions mitochondria (for item 10).
- `enzymes.png`: a photo of a handwritten note on enzymes.
- Covered question for the tutor: "What does a ribosome do?"
- Not covered question for the tutor: "What is the capital of France?"
- For item 31: start the app once with a wrong model key.
