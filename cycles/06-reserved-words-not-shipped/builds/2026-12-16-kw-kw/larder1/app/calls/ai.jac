"""The AI endpoints: read a pasted recipe into a draft, save a reviewed draft, and suggest substitutes."""

def:prot read_pasted(text: str) -> DraftResult;

def:prot save_draft(draft: RecipeDraft) -> RecipeCard;

def:prot suggest_substitutes(recipe_id: str, allergen: str) -> SubstituteResult;
