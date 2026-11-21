import { useEffect, useState } from "react";
import { Link, Navigate, Outlet, Route, Routes, useLocation, useNavigate } from "react-router-dom";
import { isLoggedIn, logout } from "./api";
import Login from "./pages/Login";
import PeoplePage from "./pages/PeoplePage";
import PersonPage from "./pages/PersonPage";

function Shell() {
  const nav = useNavigate();
  const loc = useLocation();
  const [loggedIn, setLoggedIn] = useState(isLoggedIn());
  useEffect(() => setLoggedIn(isLoggedIn()), [loc.pathname]);
  return (
    <div>
      <header>
        <Link to="/people">Contact web</Link>
        {loggedIn && (
          <button
            onClick={async () => {
              await logout();
              setLoggedIn(false);
              nav("/login");
            }}
          >
            Log out
          </button>
        )}
      </header>
      <main>
        <Outlet />
      </main>
    </div>
  );
}

function RequireLogin() {
  return isLoggedIn() ? <Outlet /> : <Navigate to="/login" replace />;
}

export default function App() {
  return (
    <Routes>
      <Route element={<Shell />}>
        <Route path="/login" element={<Login />} />
        <Route element={<RequireLogin />}>
          <Route path="/people" element={<PeoplePage />} />
          <Route path="/people/:id" element={<PersonPage />} />
        </Route>
        <Route path="*" element={<Navigate to="/people" replace />} />
      </Route>
    </Routes>
  );
}
