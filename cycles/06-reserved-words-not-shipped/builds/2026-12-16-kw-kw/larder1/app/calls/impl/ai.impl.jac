impl read_pasted(text: str) -> DraftResult {
    return read_pasted_text(text);
}

impl save_draft(draft: RecipeDraft) -> RecipeCard {
    return recipe_card(save_draft_now(draft));
}

impl suggest_substitutes(recipe_id: str, allergen: str) -> SubstituteResult {
    return substitutes_for(find_recipe(recipe_id), allergen);
}
