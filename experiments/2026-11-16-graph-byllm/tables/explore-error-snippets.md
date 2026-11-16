# Error snippets from explore transcripts (up to 4 per code)

## E0001
```
explore-b-contacts__none__r1: error[E0001]: Expected 'STRING', got '('
       23 | sem Contact = (
       24 |     "A single person's contact details, as found in a piece of free text such as "
          |               ^
explore-b-contacts__none__r1: error[E0001]: Expected 'STRING', got '('
       29 | sem Contact.phone = (
       30 |     "The person's phone number, exactly as written in the text (keep whatever "
          |                     ^
explore-b-tools__none__r1: error[E0001]: Expected 'in', got ','
        8 |     for root, dirs, files in os.walk(dirpath) {
        9 |         for fn in files {
          |             ^
explore-b-tools__none__r1: error[E0001]: Expected '{', got ','
        8 |     for root, dirs, files in os.walk(dirpath) {
        9 |         for fn in files {
          |                   ^
```

## E0002
```
explore-b-tools__none__r1: error[E0002]: Missing ';'
        6 |     import:py inspect;
        7 |     print(inspect.signature(MockLLM.__init__));
          |           ^
explore-b-tools__none__r1: error[E0002]: Missing ';'
        6 |     import:py inspect;
        7 |     print(inspect.signature(MockLLM.__init__));
          |            ^^
explore-b-tools__none__r1: error[E0002]: Missing ';'
        6 |     import:py inspect;
        7 |     print(inspect.signature(MockLLM.__init__));
          |               ^^^^^^^
explore-b-tools__none__r1: error[E0002]: Missing ';'
        8 |     for root, dirs, files in os.walk(dirpath) {
        9 |         for fn in files {
          |                                               ^
```

## E0004
```
explore-b-tools__none__r1: error[E0004]: Unexpected token in expression: ':'
        6 |     import:py inspect;
        7 |     print(inspect.signature(MockLLM.__init__));
          |           ^
explore-g-feed__none__r1: error[E0004]: Unexpected token in expression: '-->'
       18 |         for u in [here-->:Follows:-->(`?User)] {
       19 |             for p in [u-->:Authored:-->(`?Post)] {
          |                                   ^^^
explore-g-feed__none__r1: error[E0004]: Unexpected token in expression: 'ERROR'
       18 |         for u in [here-->:Follows:-->(`?User)] {
       19 |             for p in [u-->:Authored:-->(`?Post)] {
          |                                       ^
explore-g-feed__none__r1: error[E0004]: Unexpected token in expression: ']'
       18 |         for u in [here-->:Follows:-->(`?User)] {
       19 |             for p in [u-->:Authored:-->(`?Post)] {
          |                                              ^
```

## E0005
```
explore-b-contacts__none__r1: error[E0005]: Unexpected token ')'
       26 | );
       27 | sem Contact.name = "The person's full name, as written in the text.";
          | ^
explore-b-contacts__none__r1: error[E0005]: Unexpected token ')'
       33 | );
       34 | 
          | ^
explore-b-tools__none__r1: error[E0005]: Unexpected token '}'
       14 |     }
       15 | }
          |     ^
explore-b-tools__none__r1: error[E0005]: Unexpected token '}'
       15 | }
       16 | 
          | ^
```

## E0006
```
explore-g-feed__none__r1: error[E0006]: Unexpected token
       25 |         self.feed.sort(key=lambda p: Post -> int { return -p.timestamp; });
       26 |     }
          |                                    ^
explore-x-kb__none__r1: error[E0006]: Unexpected token
       18 |         print("all neighbors:", [here -->]);
       19 |         print("doc filter:", [here -->:HasDoc:-->]);
          |                                       ^
```

## E0013
```
explore-b-tools__none__r1: error[E0013]: 'for' is a keyword and cannot be used as a variable name
        9 |         for fn in files {
       10 |             if "llm" in fn.lower() {
          |         ^^^
explore-b-tools__none__r1: error[E0013]: 'if' is a keyword and cannot be used as a variable name
       10 |             if "llm" in fn.lower() {
       11 |                 print(os.path.join(root, fn));
          |             ^^
explore-g-feed__none__r1: error[E0013]: 'for' is a keyword and cannot be used as a variable name
       19 |             for p in [u-->:Authored:-->(`?Post)] {
       20 |                 self.feed.append(p);
          |             ^^^
explore-g-feed__none__r1: error[E0013]: 'walker' is a keyword and cannot be used as a variable name
       31 |     walker = BuildFeed();
       32 |     user spawn walker;
          |     ^^^^^^
```

## E0022
```
explore-g-feed__none__r1: error[E0022]: Expected '{' after lambda parameters
       25 |         self.feed.sort(key=lambda p: Post -> int { return -p.timestamp; });
       26 |     }
          |                                   ^
```

## E0024
```
explore-b-tools__none__r1: error[E0024]: Cannot assign to 'root' -- it is a built-in reference, not a variable
        8 |     for root, dirs, files in os.walk(dirpath) {
        9 |         for fn in files {
          |         ^^^^
```

## E0030
```
explore-b-contacts__none__r1: error[E0030]: Unexpected semicolon at module level
       26 | );
       27 | sem Contact.name = "The person's full name, as written in the text.";
          |  ^
explore-b-contacts__none__r1: error[E0030]: Unexpected semicolon at module level
       33 | );
       34 | 
          |  ^
```

## E0105
```
explore-g-feed__none__r1: error[E0105]: Unexpected character: '`'
       18 |         for u in [here-->:Follows:-->(`?User)] {
       19 |             for p in [u-->:Authored:-->(`?Post)] {
          |                                       ^
explore-g-feed__none__r1: error[E0105]: Unexpected character: '`'
       19 |             for p in [u-->:Authored:-->(`?Post)] {
       20 |                 self.feed.append(p);
          |                                         ^
explore-g-tasks__none__r1: error[E0105]: Unexpected character: '`'
       14 |         visit [-->(`?Task)];
       15 |     }
          |                    ^
explore-g-tasks__none__r1: error[E0105]: Unexpected character: '`'
       29 |         visit [here --> (`?DependsOn) --> (`?Task)];
       30 |         self.visiting.remove(here.name);
          |                          ^
```

## E1030
```
explore-b-triage__none__r1: error[E1030]: Type "LLMModel" has no attribute "__file__"
        5 |     print(jaclang.byllm.llm.__file__);
        6 | }
          |                             ^^^^^^^^
explore-g-library__today-graph__r1: error[E1030]: Type "Link" has no attribute "target"
       21 |         print(e.day, e.target.name);
       22 |     }
          |                        ^^^^^^
```

## E1032
```
explore-b-tools__none__r1: error[E1032]: Type is Unknown, cannot access attribute "signature"
        7 |     print(inspect.signature(MockLLM.__init__));
        8 |     print("----");
          |                   ^^^^^^^^^
explore-b-tools__none__r1: error[E1032]: Type is Unknown, cannot access attribute "lower"
       10 |             if "llm" in fn.lower() {
       11 |                 print(os.path.join(root, fn));
          |                            ^^^^^
explore-g-routes__none__r1: error[E1032]: Type is Unknown, cannot access attribute "best"
       66 |     for name in sorted(result.best.keys()) {
       67 |         print(f"  {name}: {result.best[name]} km");
          |                               ^^^^
explore-g-routes__none__r1: error[E1032]: Type is Unknown, cannot access attribute "best"
       67 |         print(f"  {name}: {result.best[name]} km");
       68 |     }
          |                                   ^^^^
```

## E1036
```
explore-g-tasks__none__r1: error[E1036]: Generic type "list" requires explicit type arguments
        9 |     has visiting: list = [];
       10 |     has visited: list = [];
          |                   ^^^^
explore-g-tasks__none__r1: error[E1036]: Generic type "list" requires explicit type arguments
       10 |     has visited: list = [];
       11 |     has cycle: list = [];
          |                  ^^^^
explore-g-tasks__none__r1: error[E1036]: Generic type "list" requires explicit type arguments
       11 |     has cycle: list = [];
       12 | 
          |                ^^^^
explore-g-tasks__today-graph__r1: error[E1036]: Generic type "dict" requires explicit type arguments
       14 | def topo_visit(t: Task, visited: dict, order: list[Task]) -> None {
       15 |     tid = jid(t);
          |                                  ^^^^
```

## E1053
```
explore-g-tasks__today-graph__r1: error[E1053]: Cannot assign <function find_cycle() -> list[Task]> to parameter 'obj' of type Sized
      141 |     if len(cyc) == 0 {
      142 |         print("no cycle found");
          |            ^^^
```

## E1054
```
explore-b-tools__none__r1: error[E1054]: No matching overload found for the function call with the given arguments
       11 |                 print(os.path.join(root, fn));
       12 |             }
          |                       ^^^^^^^^^^^^^^^^^^^^^^
explore-g-feed__none__r1: error[E1054]: No matching overload found for the function call with the given arguments
       25 |         self.feed.sort(key=lambda p: Post -> int { return -p.timestamp; });
       26 |     }
          |         ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
explore-g-routes__none__r1: error[E1054]: No matching overload found for the function call with the given arguments
       66 |     for name in sorted(result.best.keys()) {
       67 |         print(f"  {name}: {result.best[name]} km");
          |                 ^^^^^^^^^^^^^^^^^^^^^^^^^^
```

## E1094
```
explore-g-tasks__none__r1: error[E1094]: Visit target must be a node, edge, path, or collection thereof, got str
       30 |             visit(dep_name);
       31 |         }
          |             ^^^^^^^^^^^^^^^^
explore-g-tasks__none__r1: error[E1094]: Visit target must be a node, edge, path, or collection thereof, got str
       36 |         visit(t.name);
       37 |     }
          |         ^^^^^^^^^^^^^^
```

## E1097
```
explore-x-router__today-both__r1: error[E1097]: Connection right operand must be a node instance
       38 |         here +>:RoutedTo:+> self.ticket;
       39 |         print(f"Routed to {here.team.name}: \"{self.ticket.text}\"");
          |                             ^^^^^^^^^^^
```

## E1099
```
explore-x-router__today-both__r1: error[E1099]: Cannot access attribute "text" for type "Ticket | NoneType"; attribute is missing from NoneType
       39 |         print(f"Routed to {here.team.name}: \"{self.ticket.text}\"");
       40 |     }
          |                                                            ^^^^
```

## E1116
```
explore-g-tasks__none__r1: error[E1116]: Walker ability trigger must be a node, edge, or `Root`, got "root"
    
```

## E1136
```
explore-x-router__today-both__r1: error[E1136]: Connection target operand is "Ticket | NoneType", but edge "RoutedTo" declares its target endpoint as "Ticket"
       38 |         here +>:RoutedTo:+> self.ticket;
       39 |         print(f"Routed to {here.team.name}: \"{self.ticket.text}\"");
          |                             ^^^^^^^^^^^
```

## E2008
```
explore-x-kb__none__r1: error[E2008]: Invalid target for context update: BinaryExpr
       25 |     t1 ++> t2 :RelatedTo:;
       26 |     root ++> t1;
          |     ^^^^^^^^^^^^^^^^^^^^
```

## E2086
```
explore-g-feed__none__r1: error[E2086]: Edge 'Follows' declares no endpoints, so every traversal through it widens to 'any'
       10 | edge Follows {}
       11 | 
          |      ^^^^^^^
explore-g-feed__none__r1: error[E2086]: Edge 'Authored' declares no endpoints, so every traversal through it widens to 'any'
       12 | edge Authored {}
       13 | 
          |      ^^^^^^^^
explore-g-routes__none__r1: error[E2086]: Edge 'Road' declares no endpoints, so every traversal through it widens to 'any'
        5 | edge Road {
        6 |     has km: float;
          |      ^^^^
explore-g-tasks__none__r1: error[E2086]: Edge 'DependsOn' declares no endpoints, so every traversal through it widens to 'any'
        6 | edge DependsOn {}
        7 | 
          |      ^^^^^^^^^
```

## E5092
```
explore-g-recipes__today-graph__r1: error[E5092]: Native lowering failed for print argument 'FuncCall')
    
```

