---
name: jac-build-app
description: Load first when asked to build an app from a plain description ("build me a ...", "I want an app where I can ..."). Turns the user's sentences into a list of data, actions and pages, adds what users expect without saying it (login on every page, each user's data private, every named detail editable and shown), maps each part to the Jac feature and the skill that covers it, and gives the check to run before saying it is done.
---

# Build an app from a user's description (jac 0.39)

No docs or examples are installed; do not search jac's install folder. This is the plan; the
detail is in the skills named below. Load each one when you reach that part.

## 1. Write the request down as a list first

Before any code, write a short list in your reply, one line per item:

- Every thing the user keeps ("a list of people", "notes", "job openings"), with every detail
  they name for it ("a headline and skills", "a company and a job title"). Each detail becomes a
  field, an input and something shown on the page. A detail named but not editable is a bug.
- Every action ("connect", "write a post", "rate how well ..."), and the page it happens on.
- Every rule on order or ranking ("newest first", "most mutual connections first").

## 2. What the user expects without saying it

- "I sign up and log in" means every page except login and signup needs a login. A logged-out
  visit to any page shows the login form, never a blank page or another user's data.
- "My", "I keep", "personal" mean each user's data is their own: nodes hang off that user's
  `root` and every server function is `def:protect`. Nothing is `def:pub` unless the user asked
  for something public. A second user who signs up sees none of the first user's data.
- An unknown address or a missing item shows a message, not an empty page.
- AI features call the real model the user named, with the key from the environment.

## 3. Which Jac feature for which words

| The user says | In Jac | Skill |
|---|---|---|
| a list of things, details of a thing | `node` with `has` fields on the user's `root` | jac-graph |
| connect, link, related, follows, works at | `edge`, and an edge query `[n ->:E:->]` | jac-graph |
| suggest, friends of friends, related through others | walk the edges (a walker or an edge-query loop), rank in Jac | jac-graph |
| the AI rates, summarises, answers, picks | `def f(...) -> Type by llm(...)` with a typed result | jac-byllm |
| sign up, log in, log out | `jacSignup`, `jacLogin`, one layout that rechecks the login | jac-webapp-auth-pages |
| pages, forms, lists, a page per item | files in `pages/`, pages `await` server functions | jac-webapp |
| more than three concerns | one `.jac` module per concern | jac-multifile |

## 4. Before you say it is done

1. `jac check .` and `jac build` both pass.
2. Start the app with `jac run main.jac` and go through the request in the browser, one sentence
   at a time, from the home page using only links and buttons (no typed addresses).
3. Log out and open the home page and one item page: each shows the login form.
4. Sign up as a second user: none of the first user's data is visible. Log back in as the first
   user: everything is still there.

If a step fails, fix it and run all four again. Say what you checked, not what should work.
