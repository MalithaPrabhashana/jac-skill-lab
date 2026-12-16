# What each scouting app exercises (the builders never see this)

| Rule | Larder (web + AI) | Planboard (command line) | Plotkeeper (agent with tools) |
|---|---|---|---|
| G2 named edges with data | uses with a quantity | waits-for with gap and reason | helps/harms between plants |
| G3 kinds as types | a use is an ingredient or a recipe | task / approval / milestone | helps vs harms (two edge types or a kind field) |
| G5-G7 unknown depth, visited guard, walker result | cost, allergens, used-in, loop check | blocked-by, impact, unowned, loops | "if I remove X, what is affected" |
| G4 filters | ingredients by allergen | open items, ready | what needs water, what fits a bed |
| C6 tests | not asked | asked | asked, without the AI |
| AI | structured output (pasted recipe), suggestions with reasons | none | tools, conversation, streaming, ask before acting |
