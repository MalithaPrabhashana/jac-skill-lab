## Per area and arm

| Area | Arm | Runs | Pass | Turns/run | Cost/run | Failed checks/run | Crashes | Checks to clean (avg) | Guide attempts |
|---|---|---|---|---|---|---|---|---|---|
| both | none | 4 | 4/4 | 49.0 | $0.83 | 1.0 | 0 | 1.2 | 13 |
| both | today-both | 4 | 4/4 | 24.2 | $0.50 | 0.2 | 0 | 1.2 | 3 |
| byllm | none | 6 | 6/6 | 44.3 | $0.79 | 0.5 | 0 | 1.3 | 7 |
| byllm | today-byllm | 6 | 6/6 | 9.7 | $0.19 | 0.0 | 0 | 1.0 | 3 |
| graph | none | 6 | 6/6 | 40.8 | $0.81 | 2.0 | 0 | 2.2 | 13 |
| graph | today-graph | 6 | 6/6 | 17.0 | $0.33 | 0.5 | 0 | 1.3 | 3 |

## both: codes by number of runs that hit them

| Code | none | today-both | First message |
|---|---|---|---|
| W1051 | 2 | 2 | Expression type could not be resolved (Unknown) |
| E0002 | 1 | 0 | Missing ';' |
| E2086 | 1 | 0 | Edge 'RelatedTo' declares no endpoints, so every traversal through it widens to 'any' |
| E2008 | 1 | 0 | Invalid target for context update: BinaryExpr |
| E0004 | 1 | 0 | Unexpected token in expression: ':' |
| E0105 | 1 | 0 | Unexpected character: '`' |
| E1032 | 1 | 0 | Type is Unknown, cannot access attribute "Doc" |
| E0001 | 1 | 0 | Expected '{', got ':' |
| E0006 | 1 | 0 | Unexpected token |
| W2001 | 1 | 0 | Name ':' may be undefined |
| W2003 | 1 | 0 | 'RelatedTo' is defined but never used |
| W2074 | 0 | 1 | f-string has no placeholders — use a regular string |
| E1099 | 0 | 1 | Cannot access attribute "text" for type "Ticket \| NoneType"; attribute is missing from NoneType |
| E1136 | 0 | 1 | Connection target operand is "Ticket \| NoneType", but edge "RoutedTo" declares its target endpoint as "Ticket" |
| E1097 | 0 | 1 | Connection right operand must be a node instance |

## byllm: codes by number of runs that hit them

| Code | none | today-byllm | First message |
|---|---|---|---|
| W1037 | 1 | 1 | Explicit 'any' type annotation disables type checking here; consider a more specific type |
| E0001 | 2 | 0 | Expected 'STRING', got '(' |
| E0005 | 2 | 0 | Unexpected token ')' |
| W3037 | 1 | 0 | Unnecessary '-> None' return type annotation on 'deposit'; functions without a return statement implicitly return None [unnecessary-none-return] |
| E0030 | 1 | 0 | Unexpected semicolon at module level |
| E0002 | 1 | 0 | Missing ';' |
| E1032 | 1 | 0 | Type is Unknown, cannot access attribute "signature" |
| E0004 | 1 | 0 | Unexpected token in expression: ':' |
| E0013 | 1 | 0 | 'for' is a keyword and cannot be used as a variable name |
| E1054 | 1 | 0 | No matching overload found for the function call with the given arguments |
| E0024 | 1 | 0 | Cannot assign to 'root' -- it is a built-in reference, not a variable |
| W0060 | 1 | 0 | A string on its own does nothing. Docstrings go before the declaration, not inside the body; write a note inside a body as a # comment. |
| E1030 | 1 | 0 | Type "LLMModel" has no attribute "__file__" |

## graph: codes by number of runs that hit them

| Code | none | today-graph | First message |
|---|---|---|---|
| W1051 | 4 | 3 | Expression type could not be resolved (Unknown) |
| W3037 | 3 | 4 | Unnecessary '-> None' return type annotation on 'print_feed'; functions without a return statement implicitly return None [unnecessary-none-return] |
| E0004 | 2 | 1 | Unexpected token in expression: '-->' |
| E0002 | 2 | 1 | Missing ']' |
| E2086 | 3 | 0 | Edge 'Follows' declares no endpoints, so every traversal through it widens to 'any' |
| W2003 | 2 | 1 | 'alice' is defined but never used |
| W2001 | 2 | 1 | Name '-->' may be undefined |
| E1032 | 2 | 1 | Type is Unknown, cannot access attribute "best" |
| E0001 | 2 | 0 | Expected '{', got ':' |
| E0013 | 2 | 0 | 'for' is a keyword and cannot be used as a variable name |
| E0105 | 2 | 0 | Unexpected character: '`' |
| E1054 | 2 | 0 | No matching overload found for the function call with the given arguments |
| E1036 | 1 | 1 | Generic type "list" requires explicit type arguments |
| W3005 | 1 | 1 | Empty parentheses can be removed [remove-empty-parens] |
| E0022 | 1 | 0 | Expected '{' after lambda parameters |
| E0006 | 1 | 0 | Unexpected token |
| E1116 | 1 | 0 | Walker ability trigger must be a node, edge, or `Root`, got "root" |
| E1094 | 1 | 0 | Visit target must be a node, edge, path, or collection thereof, got str |
| W2082 | 1 | 0 | Traversal origin is "<any>", which cannot be checked against the source endpoint "Task" declared by edge "DependsOn" |
| E1030 | 0 | 1 | Type "Link" has no attribute "target" |
| E5092 | 0 | 1 | Native lowering failed for print argument 'FuncCall') |
| E1053 | 0 | 1 | Cannot assign <function find_cycle() -> list[Task]> to parameter 'obj' of type Sized |
