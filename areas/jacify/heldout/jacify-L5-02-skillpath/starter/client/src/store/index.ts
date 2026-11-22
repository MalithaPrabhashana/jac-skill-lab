import { configureStore } from "@reduxjs/toolkit";
import { onUnauthorized } from "../api/http";
import askReducer from "./askSlice";
import authReducer, { loggedOut } from "./authSlice";
import readyReducer from "./readySlice";
import tagReducer from "./tagSlice";
import topicReducer from "./topicSlice";
import topicsReducer from "./topicsSlice";

export const store = configureStore({
  reducer: {
    auth: authReducer,
    topics: topicsReducer,
    topic: topicReducer,
    tag: tagReducer,
    ready: readyReducer,
    ask: askReducer,
  },
});

onUnauthorized(() => store.dispatch(loggedOut()));

export type RootState = ReturnType<typeof store.getState>;
export type AppDispatch = typeof store.dispatch;
