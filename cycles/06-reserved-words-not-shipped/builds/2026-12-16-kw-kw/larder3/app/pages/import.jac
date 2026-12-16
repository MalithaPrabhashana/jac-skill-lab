"""Importing a pasted recipe: AI reads it into a draft, the cook checks and corrects it, then saves it."""

import from "@jac/runtime" { Link, RemoteError, navigate }

glob EXAMPLE: str = "Lemon Drizzle Cake (makes 8 slices)\n\n"
    "225g unsalted butter, softened\n"
    "225g caster sugar\n"
    "4 eggs\n"
    "275g self-raising flour\n"
    "1 lemon, zested and juiced\n"
    "85g icing sugar\n\n"
    "Heat the oven to 180C and line a loaf tin.\n"
    "Beat the butter and sugar until pale, then beat in the eggs one at a time.\n"
    "Fold in the flour and lemon zest.\n"
    "Bake for 45-50 minutes until a skewer comes out clean.\n"
    "Mix the lemon juice with the icing sugar and pour over the warm cake.";

obj Row {
    has kind: str,
        name: str,
        qty: str,
        unit: str,
        match_id: str,
        price: str,
        allergens: list[str];
}

def num_text(x: float) -> str;

def:pub page -> JsxPage;
