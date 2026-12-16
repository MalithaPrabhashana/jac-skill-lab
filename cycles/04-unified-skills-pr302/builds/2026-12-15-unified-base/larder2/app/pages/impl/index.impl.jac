impl page -> JsxPage {
    return <div>
        <div className="page-head">
            <div>
                <h1>Your kitchen</h1>
                <p
                    className="sub"
                >Keep ingredients and recipes, see what a dish costs and contains, and plan the week.</p>
            </div>
        </div>
        <div className="grid-2">
            <div className="card">
                <h2>Larder</h2>
                <p className="muted">Ingredients with their unit, price and allergens.</p>
                <Link to="/larder">Open the larder →</Link>
            </div>
            <div className="card">
                <h2>Recipes</h2>
                <p
                    className="muted"
                >Recipes inside recipes, with cost per serving and every allergen however deep.</p>
                <Link to="/recipes">See your recipes →</Link>
            </div>
            <div className="card">
                <h2>Import with AI</h2>
                <p
                    className="muted"
                >Paste a recipe as text and review what AI makes of it before saving.</p>
                <Link to="/import">Import a recipe →</Link>
            </div>
            <div className="card">
                <h2>Week plan</h2>
                <p
                    className="muted"
                >Put recipes on days and get one shopping list with the total cost.</p>
                <Link to="/plan">Plan the week →</Link>
            </div>
        </div>
    </div>;
}
