import { Navigate, Route, Routes } from "react-router-dom";
import RequireAuth from "./auth/RequireAuth";
import Layout from "./components/Layout";
import LoginPage from "./pages/LoginPage";
import ReadyPage from "./pages/ReadyPage";
import TagPage from "./pages/TagPage";
import TopicPage from "./pages/TopicPage";
import TopicsPage from "./pages/TopicsPage";

export default function App() {
  return (
    <Routes>
      <Route element={<Layout />}>
        <Route path="/login" element={<LoginPage />} />
        <Route element={<RequireAuth />}>
          <Route path="/topics" element={<TopicsPage />} />
          <Route path="/topics/:id" element={<TopicPage />} />
          <Route path="/tags/:tag" element={<TagPage />} />
          <Route path="/ready" element={<ReadyPage />} />
        </Route>
        <Route path="/" element={<Navigate to="/topics" replace />} />
        <Route path="*" element={<Navigate to="/topics" replace />} />
      </Route>
    </Routes>
  );
}
