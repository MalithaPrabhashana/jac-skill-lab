import { configureStore } from "@reduxjs/toolkit";
import { onUnauthorized } from "../api/http";
import askReducer from "./askSlice";
import authReducer, { loggedOut } from "./authSlice";
import jobReducer from "./jobSlice";
import jobsReducer from "./jobsSlice";
import peopleReducer from "./peopleSlice";
import personReducer from "./personSlice";

export const store = configureStore({
  reducer: {
    auth: authReducer,
    people: peopleReducer,
    person: personReducer,
    jobs: jobsReducer,
    job: jobReducer,
    ask: askReducer,
  },
});

onUnauthorized(() => store.dispatch(loggedOut()));

export type RootState = ReturnType<typeof store.getState>;
export type AppDispatch = typeof store.dispatch;
