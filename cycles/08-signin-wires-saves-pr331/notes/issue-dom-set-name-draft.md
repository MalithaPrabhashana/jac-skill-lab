Under the `dom` ui plugin, a component's `has amount` makes a `setAmount` in the generated JavaScript. A function of the same name in the space's module passes `neojac check` and `neojac build`, and the page is blank:

```text
SyntaxError: Identifier 'setAmount' has already been declared
```

It came up in one agent build on 0.6.15 (the page's helper was `def setAmount(...)`), found only through `neojac browse errors`. I would expect check to report the clash, or the generated name not to collide with a module's own names. Not reduced to a minimal case yet.

NOT READY TO FILE (12-18): a minimal case (a module-level `def setAmount` beside `has amount` in a dom component) renders fine with no browser error on 0.6.15. The build's helper must have been placed differently; not reduced further.
