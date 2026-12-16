"""The AI helpers: a pasted recipe read into a draft to review and save, and substitutes for what brings in an allergen."""

import from stdjac { ByError, RemoteRejected }

def ai_trouble(e: ByError) -> str;

def:prot read_pasted_recipe(text: str) -> DraftReply;

def:prot save_draft(draft: RecipeDraft) -> str;

def:prot suggest_substitutes(id: str, allergen: str) -> SubstituteReply;
