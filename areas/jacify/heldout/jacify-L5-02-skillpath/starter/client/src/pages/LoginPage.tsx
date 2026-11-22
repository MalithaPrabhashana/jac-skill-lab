import { useState } from "react";
import { useNavigate } from "react-router-dom";
import TextField from "../components/TextField";
import { logIn, signUp } from "../store/authSlice";
import { useAppDispatch, useAppSelector } from "../store/hooks";

export default function LoginPage() {
  const dispatch = useAppDispatch();
  const navigate = useNavigate();
  const error = useAppSelector((s) => s.auth.error);
  const [username, setUsername] = useState("");
  const [password, setPassword] = useState("");

  const run = async (action: typeof logIn | typeof signUp) => {
    const result = await dispatch(action({ username, password }));
    if (action.fulfilled.match(result)) navigate("/topics");
  };

  return (
    <div>
      <h1>Sign in</h1>
      <TextField value={username} placeholder="Username" onChange={setUsername} />
      <TextField type="password" value={password} placeholder="Password" onChange={setPassword} />
      <button onClick={() => run(logIn)}>Log in</button>
      <button onClick={() => run(signUp)}>Sign up</button>
      {error && <p>{error}</p>}
    </div>
  );
}
