# StudyGraph

Upload lecture notes, get a concept map, take quizzes on the weak spots, and ask a tutor that only knows your notes. Built with neojac 0.6.7.

## Run

    ./run.sh

Then open http://127.0.0.1:8640 and sign up. Data is kept in `.jac/data/studygraph`. `./run.sh --fresh` sets it aside and starts empty.

`tools/neojac` is the v0.6.7 release binary. It is not checked in, so a new clone needs it downloaded there.

| Variable | Default |
| --- | --- |
| `OPENAI_API_KEY` | read from `ENV_FILE`; no other key in that file is used |
| `ENV_FILE` | the `.env` path in `run.sh` |
| `JAC_STUDYGRAPH_LISTEN` | `127.0.0.1:8640` |
| `JAC_LLM_MODEL` | `gpt-6-luna` |

## Check

    tools/neojac check studygraph
    tools/neojac test

## Layout

- `shared/`: rules with no I/O: mastery and review dates, map layout, answer markup
- `server/`: the graph, the AI calls (`ai.jac`) and everything the browser can call
- `ui/`, `pages/`, `styles/`: the browser side
- `impl/` folders hold the bodies; `archwire.jac` says what may use what

## Rules worth knowing

- Mastery becomes `0.6 * old + 0.4 * score`. Below 40% is weak, below 75% is learning, the rest is strong.
- A missed concept is due the next day. Passes wait 1 day, then 3, then longer each time.
- Each account has its own graph, and every lookup starts from it, so another user's ids are refused.

## Known limits

- `run.sh` builds with `--release`. The default build stops with a neojac compiler error ("read where it is not held").
- The link to an uploaded original has a long random id and no login check: anyone given the link can open the file.
- Before serving this beyond your own machine, put it behind HTTPS.
