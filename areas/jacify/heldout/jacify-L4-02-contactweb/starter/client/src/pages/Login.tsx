import { useState } from "react";
import { useNavigate } from "react-router-dom";
import { login, signup } from "../api";

export default function Login() {
  const nav = useNavigate();
  const [username, setUsername] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");

  async function go(action: (u: string, p: string) => Promise<boolean>, failure: string) {
    if (await action(username, password)) {
      nav("/people");
    } else {
      setError(failure);
    }
  }

  return (
    <div>
      <h1>Sign in</h1>
      <input placeholder="Username" value={username} onChange={(e) => setUsername(e.target.value)} />
      <input
        type="password"
        placeholder="Password"
        value={password}
        onChange={(e) => setPassword(e.target.value)}
      />
      <button onClick={() => go(login, "Login failed")}>Log in</button>
      <button onClick={() => go(signup, "Sign up failed")}>Sign up</button>
      {error && <p>{error}</p>}
    </div>
  );
}
