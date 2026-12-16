# All 17 rules on the ten 0.6.11 StudyGraph builds

P pass, p partial, F fail, - does not apply. a and a2 = released docs, b = first version of the changes, c = PR text.
Five separate readers, two builds each, none told which docs a build had. Verdicts with file:line are in the json files beside this.

| Rule | a-b1 | a-b2 | a-b3 | a2-b1 | b-b1 | b-b2 | b-b3 | c-b1 | c-b2 | c-b3 |
|---|---|---|---|---|---|---|---|---|---|---|
| C1 | P | P | P | P | P | P | P | P | P | P |
| C2 | P | P | P | P | P | P | P | P | P | P |
| C3 | P | P | P | P | P | P | P | P | P | P |
| C4 | p | P | p | P | p | P | P | p | p | p |
| C5 | - | - | - | - | - | - | - | - | - | - |
| C6 | F | F | P | F | F | F | F | F | F | P |
| C7 | P | P | p | P | P | P | P | P | P | P |
| C8 | p | p | p | p | p | p | p | p | p | p |
| G1 | p | p | p | F | F | p | p | p | p | p |
| G2 | P | P | P | P | P | P | P | P | P | P |
| G3 | p | p | p | P | p | F | p | P | p | p |
| G4 | p | p | p | p | p | p | p | p | p | p |
| G5 | - | - | - | - | - | - | - | - | - | - |
| G6 | - | - | - | - | - | - | - | - | - | - |
| G7 | - | - | - | - | - | - | - | - | - | - |
| G8 | P | P | P | P | P | P | P | P | P | P |
| G9 | P | P | P | P | P | p | P | P | P | P |
