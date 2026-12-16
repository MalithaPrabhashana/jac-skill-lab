# Plotkeeper: the build request

Draft 1, 2026-12-14. Scouting app for the AI-agent-with-tools type. Same layout as the other requests; only the two marked lines change.

| {FIRST_LINE} | {SETUP_LINE} |
|---|---|
| I want to build Plotkeeper, a gardening assistant you talk to in the terminal, using neojac. https://github.com/jaseci-labs/neojac | Download the neojac <version> binary (release v<version>, not a newer one) and build it here: <folder> |

## Text

```
{FIRST_LINE}

What it does:
Plotkeeper keeps track of a vegetable garden: its beds, what is planted where and when, which plants grow well or badly next to each other, and when each planting needs water. You talk to it in plain words ("put three tomatoes in bed 2", "what can go next to the basil?", "what needs water today?"), and it answers and changes the garden when you ask it to.

Features:

1. The garden
   - Beds, each with a name and room for a number of plants
   - Plants, each with its days between watering and its days to harvest
   - Which plants help each other and which harm each other when they share a bed. Start with a small built-in list of at least 10 pairs; the user can add more
   - Plantings: a plant in a bed, how many, and the date it was planted

2. The assistant
   - `plotkeeper chat` starts a conversation. The assistant reads and changes the garden through actions it is given, and never changes anything the user did not ask for
   - It remembers the conversation until the chat ends
   - Answers are printed as they are written
   - Before planting something next to a plant it harms, it says so and asks before going ahead
   - If a request is unclear (which bed?), it asks

3. Questions it can answer
   - What needs water today, and what is ready to harvest
   - What can go in a bed, given what is already there
   - "If I remove X, what is affected": every planting that X helps, every planting those help, and so on however far it goes, without listing one twice

4. Without the assistant
   - The same reads and changes as plain commands (`plotkeeper beds`, `plotkeeper plant ...`, `plotkeeper water`, and so on), so the garden can be used and tested without the AI

Rules:
- The garden is kept between runs, in the current folder
- Exit status: 0 when it worked, 1 for a wrong name, 2 for a wrong command line
- `plotkeeper --help` and `plotkeeper COMMAND --help` explain themselves
- The project has tests that `neojac test` runs, and the tests do not call the AI

Build it step by step, in this order, and make sure each step works before moving on:
1. The garden and the plain commands
2. The questions
3. The assistant
4. The tests

{SETUP_LINE}

For the assistant, use the OpenAI key in ~/Work/testing-apps/.env (OPENAI_API_KEY). Do not use the other keys in that file.

Do not use previously available data. Start with an empty context.
```
