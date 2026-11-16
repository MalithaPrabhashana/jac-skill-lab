## Per area and arm

| Area | Arm | Runs | Pass | Turns/run | Cost/run | Failed checks/run | Crashes | Checks to clean (avg) | Guide attempts |
|---|---|---|---|---|---|---|---|---|---|
| byllm | new-byllm | 6 | 6/6 | 6.7 | $0.13 | 0.2 | 0 | 1.2 | 0 |
| byllm | new-merged | 6 | 6/6 | 6.8 | $0.14 | 0.2 | 0 | 1.2 | 0 |
| byllm | new-split | 3 | 3/3 | 7.0 | $0.13 | 0.3 | 0 | 1.3 | 0 |
| byllm | none | 6 | 6/6 | 46.3 | $1.02 | 1.0 | 1 | 1.2 | 0 |
| byllm | today-byllm | 6 | 6/6 | 10.0 | $0.20 | 0.7 | 0 | 1.5 | 0 |
| graph | new-graph | 6 | 6/6 | 12.5 | $0.27 | 0.2 | 0 | 1.0 | 0 |
| graph | new-merged | 6 | 5/6 | 15.5 | $0.35 | 0.3 | 0 | 1.2 | 0 |
| graph | new-split | 3 | 3/3 | 11.3 | $0.25 | 0.3 | 0 | 1.3 | 1 |
| graph | none | 6 | 5/6 | 47.0 | $1.09 | 4.5 | 0 | 1.5 | 1 |
| graph | today-graph | 6 | 6/6 | 45.7 | $1.06 | 2.0 | 0 | 1.5 | 8 |
| other | new-merged | 4 | 4/4 | 7.5 | $0.18 | 0.2 | 0 | 1.2 | 0 |
| other | new-split | 4 | 4/4 | 8.0 | $0.15 | 0.0 | 0 | 1.0 | 0 |
| other | none | 4 | 2/4 | 14.0 | $0.30 | 2.0 | 2 | 1.5 | 3 |
| other | today-both | 4 | 4/4 | 14.2 | $0.30 | 0.2 | 0 | 1.2 | 0 |

## byllm: codes by number of runs that hit them

| Code | new-byllm | new-merged | new-split | none | today-byllm | First message |
|---|---|---|---|---|---|---|
| W3005 | 4 | 4 | 2 | 4 | 4 | Empty parentheses can be removed [remove-empty-parens] |
| W1037 | 2 | 2 | 1 | 2 | 2 | Explicit 'any' type annotation disables type checking here; consider a more specific type |
| W3037 | 2 | 2 | 1 | 2 | 2 | Unnecessary '-> None' return type annotation on 'restart'; functions without a return statement implicitly return None [unnecessary-none-return] |
| E0001 | 1 | 1 | 1 | 3 | 2 | Expected 'in', got ',' |
| W1051 | 1 | 1 | 1 | 2 | 2 | Expression type could not be resolved (Unknown) |
| W2001 | 1 | 1 | 1 | 2 | 2 | Name 'on' may be undefined |
| W2058 | 1 | 0 | 0 | 2 | 1 | Comparison to None should use 'is' or 'is not', not '==' |
| E0013 | 0 | 0 | 0 | 2 | 0 | 'root' is a keyword and cannot be used as a variable name |
| W3021 | 0 | 0 | 1 | 0 | 0 | Unnecessary 'else' after 'return' [unnecessary-else-after-return] |
| W2003 | 0 | 0 | 0 | 1 | 0 | 'e' is defined but never used |
| E1053 | 0 | 0 | 0 | 1 | 0 | Cannot assign ModuleType \| NoneType to parameter 'object' of type ModuleType \| type[Any] \| MethodType \| FunctionType \| TracebackType \| FrameType \| CodeType \| Ca |
| E0024 | 0 | 0 | 0 | 1 | 0 | Cannot assign to 'root' -- it is a built-in reference, not a variable |
| E0002 | 0 | 0 | 0 | 1 | 0 | Missing ';' |
| E1054 | 0 | 0 | 0 | 1 | 0 | No matching overload found for the function call with the given arguments |
| E0005 | 0 | 0 | 0 | 1 | 0 | Unexpected token '}' |
| E5092 | 0 | 0 | 0 | 1 | 0 | Native lowering failed for function 'walk_dir') |
| RUNTIME | 0 | 0 | 0 | 1 | 0 | ✖ Error: error[E1053]: Cannot assign ModuleType \| NoneType to parameter 'object' of type ModuleType \| type[Any] \| MethodType \| FunctionType \| TracebackType \| Fr |
| E1052 | 0 | 0 | 0 | 1 | 0 | Named argument 'memory' does not match any parameter |

## graph: codes by number of runs that hit them

| Code | new-graph | new-merged | new-split | none | today-graph | First message |
|---|---|---|---|---|---|---|
| W1051 | 6 | 6 | 3 | 6 | 6 | Expression type could not be resolved (Unknown) |
| W3037 | 5 | 4 | 3 | 6 | 6 | Unnecessary '-> None' return type annotation on 'link'; functions without a return statement implicitly return None [unnecessary-none-return] |
| W2075 | 4 | 4 | 2 | 4 | 4 | Redundant comparison to boolean literal — use the expression directly |
| E1030 | 1 | 0 | 1 | 5 | 4 | Type "Link" has no attribute "target" |
| W2001 | 0 | 0 | 0 | 4 | 5 | Name 'not' may be undefined |
| E0004 | 0 | 0 | 0 | 4 | 4 | Unexpected token in expression: ']' |
| E0001 | 0 | 0 | 0 | 4 | 4 | Expected ':->', got 'NAME' |
| E0013 | 0 | 0 | 0 | 3 | 5 | 'not' is a keyword and cannot be used as a variable name |
| E0002 | 0 | 0 | 0 | 4 | 4 | Missing ']' |
| E5092 | 1 | 3 | 0 | 3 | 0 | Native lowering failed for function 'Page') |
| E2086 | 0 | 0 | 0 | 5 | 0 | Edge 'Link' declares no endpoints, so every traversal through it widens to 'any' |
| E1033 | 0 | 0 | 0 | 3 | 2 | Member "not" not found on type "Link" |
| E1036 | 0 | 2 | 0 | 2 | 0 | Generic type "list" requires explicit type arguments |
| W2003 | 0 | 0 | 0 | 1 | 3 | 'names' is defined but never used |
| E0003 | 0 | 0 | 0 | 3 | 0 | Expected identifier, got '-->' |
| E1053 | 0 | 0 | 0 | 2 | 1 | Cannot assign <Unknown> to parameter 'object' of type str |
| E1032 | 0 | 0 | 0 | 2 | 0 | Type is Unknown, cannot access attribute "anchor" |
| E0005 | 0 | 0 | 0 | 1 | 0 | Unexpected token '}' |
| E1002 | 0 | 0 | 0 | 1 | 0 | Cannot return NoneType, expected list[str] |
| E0075 | 0 | 0 | 0 | 1 | 0 | Duplicate base class 'Person' |
| E1010 | 0 | 0 | 0 | 1 | 0 | Operator "__neg__" not supported for type "<Unknown>" |
| E5094 | 0 | 0 | 0 | 1 | 0 | Graph query filter outside the closed sublanguage: not a comparison or an ordering term |
| W1036 | 0 | 0 | 0 | 1 | 0 | Generic type "set" used without type arguments, defaulting to "set[any]"; consider adding explicit type arguments |

## other: codes by number of runs that hit them

| Code | new-merged | new-split | none | today-both | First message |
|---|---|---|---|---|---|
| W3037 | 4 | 4 | 3 | 4 | Unnecessary '-> None' return type annotation on 'cite'; functions without a return statement implicitly return None [unnecessary-none-return] |
| W1051 | 4 | 4 | 2 | 4 | Expression type could not be resolved (Unknown) |
| E0002 | 0 | 0 | 2 | 1 | Missing ']' |
| E0001 | 0 | 0 | 2 | 1 | Expected '{', got 'edge' |
| E0004 | 0 | 0 | 2 | 1 | Unexpected token in expression: '-->' |
| E2086 | 0 | 0 | 3 | 0 | Edge 'Cites' declares no endpoints, so every traversal through it widens to 'any' |
| W2058 | 1 | 0 | 1 | 0 | Comparison to None should use 'is' or 'is not', not '==' |
| E0013 | 0 | 0 | 2 | 0 | 'if' is a keyword and cannot be used as a variable name |
| W2001 | 0 | 0 | 1 | 1 | Name '-->' may be undefined |
| E0030 | 1 | 0 | 0 | 0 | Unexpected semicolon at module level |
| E1036 | 0 | 0 | 1 | 0 | Generic type "list" requires explicit type arguments |
| E1001 | 0 | 0 | 1 | 0 | Cannot assign BaseException \| NoneType to Exception |
| W2003 | 0 | 0 | 1 | 0 | 'cur' is defined but never used |
| W1037 | 0 | 0 | 1 | 0 | Explicit 'any' type annotation disables type checking here; consider a more specific type |
| RUNTIME | 0 | 0 | 1 | 0 | ✖ Error: Error executing 'run': typed-output generation failed after 4 attempt(s) (3 retries); last error: Failed to convert LLM output to 'Priority': 1 validat |
| E1053 | 0 | 0 | 1 | 0 | Cannot assign <Unknown> to parameter 'top' of type Comment |
| E1010 | 0 | 0 | 0 | 1 | Operator "__neg__" not supported for type "<Unknown>" |
| E1033 | 0 | 0 | 0 | 1 | Member "]" not found on type "Reply" |
