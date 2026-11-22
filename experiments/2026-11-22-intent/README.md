# 2026-11-22 intent: user-style prompts

Question: when the prompt is what a user would type (two or three sentences, no Jac feature
named), do agents with the feature skills build a working app that uses Jac's features? If not,
does a top-level intent skill close the gap?

Earlier task prompts were page-long contracts that named the pieces, so the prompt did the top
skill's job. Here grading is `lab/judge.sh` (a judge agent uses the app in a browser against a
user-terms checklist, gated on known-good and known-bad apps), `lab/jac_static.sh` (name-free
checks of how Jac is used) and tokens. Apps call a real model (GLM-5.3-Flash) through
`lab/llm_proxy.sh`; `SANDBOX_NET=jsl-llm`.

Plan: `explore` (feature skills only, 5 runs); if agents fall short, an intent skill from what
went wrong, a retest, and a second app. Student budget $90; judging is about $0.80 a run on top.
