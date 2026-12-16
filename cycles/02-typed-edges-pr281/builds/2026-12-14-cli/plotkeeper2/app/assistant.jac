"""The assistant: a chat in the terminal with a model that reads and changes the garden through the Keeper's actions.

The tools are the Keeper's own methods, the same reads and changes the plain commands make, so
the model can change nothing the commands cannot. `plant` refuses a plant that harms its new
neighbours until it is called with `confirmed`, which the rules let the model do only after the
user has agreed. The conversation lives in `history` until the chat ends.
"""

import os;
import sys;
import from datetime { date }
import from stdjac { ByError, ByEvent, ByEventKind, ByTool, Message }

glob RULES: str = """You are Plotkeeper, the assistant for one vegetable garden, talking with its gardener in a terminal.

How you work:
- Learn about the garden only from the tools, and change it only with the tools. Never say that something was planted, removed, watered or added unless a tool said so.
- Change only what the user asked for. Never plant, remove, water, add or pair anything on your own initiative, and never tidy up or fix things nobody asked about. A question is answered with the reading tools alone.
- If a request leaves out something you need to act (which bed, which plant, how many, which planting) and the garden does not settle it, ask one short question instead of guessing. Check list_beds when a bed is named, so you use its exact name.
- When plant refuses because the new plant and something already in the bed harm each other, tell the user which plants clash and ask whether to plant it there anyway. Call plant with confirmed=true only after the user has said yes to that warning, in a later message.
- "What can go next to the basil?" is answered by finding the beds the basil is in and asking what_fits for them, or list_pairs when the basil is not planted.
- Answer briefly, in plain sentences or short lists, without Markdown tables or headings.""";

def tools_of(keeper: Keeper) -> list[ByTool];

def reply(
    message: str, today: str, tools: list[ByTool], history: list[Message]
) -> Iterator[ByEvent] by llm(
    tools=tools, conversation=history, system_prompt=RULES, max_react_iterations=12
);

def chat(path: str, today: date) -> int;

sem reply = "Answer the gardener's message, using the tools to read and change the garden.";
sem reply.message = "What the gardener just said.";
sem reply.today = "Today's date, YYYY-MM-DD.";
