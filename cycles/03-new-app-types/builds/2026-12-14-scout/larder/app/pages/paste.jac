"""Paste a recipe: AI reads it into ingredients, quantities and steps, and the cook reviews it before it is saved."""

import from "@jac/runtime" { RemoteError, navigate }

glob ALLERGEN_CHOICES: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"],
     SAMPLE: str = "Classic pancakes\n"
         "Serves 4\n\n"
         "1 1/2 cups all-purpose flour\n"
         "3 1/2 tsp baking powder\n"
         "1 tbsp sugar\n"
         "1 1/4 cups milk\n"
         "1 egg\n"
         "3 tbsp melted butter\n\n"
         "Mix the flour, baking powder and sugar. Make a well, pour in the milk, egg and butter, "
         "and mix until smooth. Cook 1/4 cup of batter per pancake on a hot greased pan until "
         "golden on both sides.";

def:pub page -> JsxPage;
