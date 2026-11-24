"""recipes - Client-Side UI.

Wires up the shared navigation bar and the three pages behind a router.
"""

import from 'react-router-dom' { BrowserRouter as Router, Routes, Route }

import from .nav_bar { NavBar }
import from .home_page { HomePage }
import from .recipe_detail_page { RecipeDetailPage }
import from .new_recipe_page { NewRecipePage }

def:pub app -> JsxElement {
    <Router>
        <NavBar/>
        <Routes>
            <Route path="/" element={<HomePage/>}/>
            <Route path="/new" element={<NewRecipePage/>}/>
            <Route path="/recipes/:id" element={<RecipeDetailPage/>}/>
        </Routes>
    </Router>
}
