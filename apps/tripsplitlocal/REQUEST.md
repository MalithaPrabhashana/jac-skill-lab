# Tripsplit: the build request

Draft 1, 2026-12-18. A harder app: several users who sign in, data that is things joined by
relationships (people, trips, expenses, who paid and who shares), a walk over that graph to work
out balances, a job on a schedule, and a page. Tests auth, graph and walkers, jobs/schedule,
pages and archwire together. Same layout as the other requests; only the two marked lines change.

| {FIRST_LINE} | {SETUP_LINE} |
|---|---|
| I want to build Tripsplit, a shared trip-expense web app, using neojac. https://github.com/jaseci-labs/neojac | neojac <version> (release v<version>) is already installed at ~/.local/bin/neojac; use it, and build it here: <folder> |

## Text

```
{FIRST_LINE}

What it does:
Friends going on a trip together log what each of them paid, and Tripsplit works out who owes whom. Each person has their own account and sees only the trips they are a member of.

Features:

1. Accounts
   - Sign up and sign in with an email and a password; sign out
   - Every page and action except sign up and sign in needs a signed-in person

2. Trips and members
   - Create a trip with a name and a currency; the creator is its first member
   - A trip has an invite code; anyone signed in who enters the code joins the trip
   - A member can leave a trip only when their balance in it is zero
   - A person sees only the trips they are a member of, and nobody else's

3. Expenses
   - Add an expense to a trip: what it was for, the amount, who paid (one member), and which members share it (some or all)
   - A share is equal by default; it can instead be given as exact amounts per member, which must add up to the amount
   - Edit and delete an expense; any member of the trip can
   - The trip page lists its expenses, newest first

4. Balances and settling up
   - For each member of a trip: how much they paid, how much they owe, and their balance
   - A "settle up" list: the fewest payments that bring every balance to zero (for example "Ana pays Ben 12.50")
   - Record a payment from one member to another; it changes the balances like an expense does
   - Amounts are exact to the cent: three people sharing 10.00 owe 3.34, 3.33 and 3.33, and the balances always add up to zero

5. A daily reminder
   - Once a day, every member who owes more than 20.00 in a trip gets a reminder in the app: "You owe 34.10 in Lisbon 2027"
   - The reminders show on the person's home page until they dismiss them

Rules:
- Save everything, so restarting the server never loses data
- The page works at 375 pixels wide (a phone) and on a desktop
- The project has tests that `neojac test` runs, including the money rules (shares to the cent, balances adding up to zero, the fewest payments) and that a person cannot see or change a trip they are not a member of

Build it step by step, in this order, and make sure each step works before moving on:
1. Accounts
2. Trips, members and invite codes
3. Expenses and shares, with the tests for the money rules
4. Balances, settle up and payments
5. The daily reminder

{SETUP_LINE}

Do not use previously available data. Start with an empty context.
```
