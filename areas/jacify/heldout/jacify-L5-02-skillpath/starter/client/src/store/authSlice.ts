import { createAsyncThunk, createSlice } from "@reduxjs/toolkit";
import * as authApi from "../api/authApi";
import { tokenStorage } from "../auth/tokenStorage";

interface AuthState {
  token: string | null;
  error: string;
  pending: boolean;
}

const initialState: AuthState = { token: tokenStorage.get(), error: "", pending: false };

interface Credentials {
  username: string;
  password: string;
}

export const logIn = createAsyncThunk("auth/logIn", async ({ username, password }: Credentials, { rejectWithValue }) => {
  try {
    return await authApi.login(username, password);
  } catch {
    return rejectWithValue("Login failed");
  }
});

export const signUp = createAsyncThunk("auth/signUp", async ({ username, password }: Credentials, { rejectWithValue }) => {
  try {
    await authApi.signup(username, password);
  } catch {
    return rejectWithValue("Sign up failed");
  }
  try {
    return await authApi.login(username, password);
  } catch {
    return rejectWithValue("Login failed");
  }
});

const authSlice = createSlice({
  name: "auth",
  initialState,
  reducers: {
    loggedOut(state) {
      tokenStorage.clear();
      state.token = null;
      state.error = "";
    },
    clearError(state) {
      state.error = "";
    },
  },
  extraReducers: (builder) => {
    for (const thunk of [logIn, signUp]) {
      builder
        .addCase(thunk.pending, (state) => {
          state.pending = true;
          state.error = "";
        })
        .addCase(thunk.fulfilled, (state, action) => {
          tokenStorage.set(action.payload);
          state.token = action.payload;
          state.pending = false;
        })
        .addCase(thunk.rejected, (state, action) => {
          state.pending = false;
          state.error = (action.payload as string) ?? "Login failed";
        });
    }
  },
});

export const { loggedOut, clearError } = authSlice.actions;
export default authSlice.reducer;
