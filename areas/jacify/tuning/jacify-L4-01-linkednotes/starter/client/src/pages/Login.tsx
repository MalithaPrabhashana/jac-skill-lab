import { useState } from "react";
import { useNavigate } from "react-router-dom";
import { login, signup } from "../api";

export default function Login() {
  const nav = useNavigate();
  const [username, setUsername] = useState("");
  const [password, setPassword] = useState("");
  const [failed, setFailed] = useState(false);

  async function go(action: (u: string, p: string) => Promise<boolean>) {
    if (await action(username, password)) {
      nav("/notes");
    } else {
      setFailed(true);
    }
  }

  return (
    <div>
      <h1>Linked notes</h1>
      <input placeholder="Username" value={username} onChange={(e) => setUsername(e.target.value)} />
      <input
        type="password"
        placeholder="Password"
        value={password}
        onChange={(e) => setPassword(e.target.value)}
      />
      <button onClick={() => go(login)}>Log in</button>
      <button onClick={() => go(signup)}>Sign up</button>
      {failed && <p>Login failed</p>}
    </div>
  );
}
