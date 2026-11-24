"""recipes - Server-Side Data Layer.

Recipes are stored as `Recipe` nodes on the graph and persist across
restarts. The walkers below are the API the client calls with `root spawn`.

They are `:pub`, so they need no login: `root` is the shared global graph
and everyone reads and writes the same set of recipes.
"""

import uuid;

node Recipe {
    has id: str,
        title: str,
        ingredients: list[str],
        steps: str;
}

walker:pub ListRecipes {
    """Report every recipe on the graph, one report per node."""
    has reports: list[Recipe] = [];

    can collect with Root entry {
        visit [-->];
    }

    can gather with Recipe entry {
        report here;
    }
}

walker:pub GetRecipe {
    """Report the recipe with the matching id, if any."""
    has id: str,
        reports: list[Recipe] = [];

    can collect with Root entry {
        visit [-->];
    }

    can gather with Recipe entry {
        if here.id == self.id {
            report here;
        }
    }
}

walker:pub CreateRecipe {
    """Create a new recipe and report the created node."""
    has title: str,
        ingredients: list[str],
        steps: str,
        reports: list[Recipe] = [];

    can create with Root entry {
        new_id = str(uuid.uuid4());
        report here ++> Recipe(
            id=new_id, title=self.title, ingredients=self.ingredients, steps=self.steps
        );
    }
}
