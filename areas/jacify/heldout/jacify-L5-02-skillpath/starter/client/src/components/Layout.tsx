import { Link, Outlet, useLocation, useNavigate } from "react-router-dom";
import { loggedOut } from "../store/authSlice";
import { useAppDispatch, useAppSelector } from "../store/hooks";

export default function Layout() {
  const token = useAppSelector((s) => s.auth.token);
  const dispatch = useAppDispatch();
  const navigate = useNavigate();
  const location = useLocation();
  const signedIn = Boolean(token) && location.pathname !== "/login";

  const logOut = () => {
    dispatch(loggedOut());
    navigate("/login");
  };

  return (
    <div>
      {signedIn && (
        <header>
          <Link to="/topics">Topics</Link>
          <Link to="/ready">Ready</Link>
          <button onClick={logOut}>Log out</button>
        </header>
      )}
      <main>
        <Outlet />
      </main>
    </div>
  );
}
