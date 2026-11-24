import { useEffect, useState } from "react";
import { Navigate, Outlet, Route, Routes, useLocation, useNavigate } from "react-router-dom";
import { isLoggedIn, logout } from "./api";
import Login from "./pages/Login";
import NotePage from "./pages/NotePage";
import NotesPage from "./pages/NotesPage";

function Shell() {
  const nav = useNavigate();
  const loc = useLocation();
  const [loggedIn, setLoggedIn] = useState(isLoggedIn());
  useEffect(() => setLoggedIn(isLoggedIn()), [loc.pathname]);
  return (
    <div>
      {loggedIn && (
        <nav>
          <button
            onClick={async () => {
              await logout();
              setLoggedIn(false);
              nav("/login");
            }}
          >
            Log out
          </button>
        </nav>
      )}
      <Outlet />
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
          <Route path="/notes" element={<NotesPage />} />
          <Route path="/notes/:id" element={<NotePage />} />
        </Route>
        <Route path="*" element={<Navigate to="/notes" replace />} />
      </Route>
    </Routes>
  );
}
