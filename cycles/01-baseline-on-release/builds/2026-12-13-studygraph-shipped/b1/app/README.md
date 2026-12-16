# StudyGraph

Upload lecture notes; StudyGraph maps the concepts in them, quizzes you on the weak ones, and
answers questions from your notes alone. Built with neojac 0.6.7.

## Run it

    ./run.sh          # http://127.0.0.1:8600
    ./run.sh 8601     # another port

It needs an OpenAI key: `OPENAI_API_KEY` from the environment, or else that one line of the nearest
`.env` in this folder or one above. neojac 0.6.7 is used from `.tools/` when it is there, otherwise
from `PATH`. The model is set in `jac.toml`.

Accounts, courses and uploaded files are kept in `.jac/data/`. Deleting that folder deletes
everything students saved.

## Where things are

| Folder | Holds |
|---|---|
| `shared/` | Types that cross between server and browser, and the mastery and streak rules |
| `ai/` | Every model call: reading scans, finding concepts, writing and grading quizzes, the tutor, the weekly summary |
| `study/` | The server's endpoints and the saved graph (`records.jac`) |
| `ui/`, `pages/`, `styles/` | The web app |
| `archwire.jac` | Which module may use what |

Declarations are in `<module>.jac`, their code in `impl/<module>.impl.jac`.

Each student's data hangs from their own root in the graph, and every endpoint looks a course up
from there, so an id from another account finds nothing.

## Spaced repetition

After each answer, mastery becomes 60% of what it was plus 40% of the answer's score. Below 40% is
weak, below 75% learning, the rest strong. Review gaps are 0, 1, 3, 7, 14, 30 and 60 days: a score
of 80% or more moves a concept to the next gap, 50% or more keeps it where it is, and less sends
it back to the start. A quiz takes the 10 weakest concepts that are due.

A streak counts days in a row with a finished quiz in any course, by the student's own clock.

## Check it

    neojac check web
    neojac test
