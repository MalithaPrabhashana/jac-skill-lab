import from store {
    add_recipe, list_recipes, get_recipe, get_available_recipes,
    share_recipe, unshare_recipe, get_recipe_shareable_with, delete_recipe, can_view_recipe
}
import from "@jac/runtime" { Link, Outlet, useParams, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
