import { createAsyncThunk, createSlice } from "@reduxjs/toolkit";
import { loggedOut } from "./authSlice";
import * as peopleApi from "../api/peopleApi";
import { PersonSummary } from "../api/types";

interface PeopleState {
  items: PersonSummary[];
  addError: string;
}

const initialState: PeopleState = { items: [], addError: "" };

export const fetchPeople = createAsyncThunk("people/fetch", () => peopleApi.listPeople());

export const createPerson = createAsyncThunk(
  "people/create",
  async (input: { name: string; headline: string; skills: string }, { dispatch }) => {
    const made = await peopleApi.addPerson(input.name, input.headline, input.skills.split(","));
    if (made) await dispatch(fetchPeople());
    return made;
  },
);

const peopleSlice = createSlice({
  name: "people",
  initialState,
  reducers: {},
  extraReducers: (builder) => {
    builder
      .addCase(loggedOut, () => initialState)
      .addCase(fetchPeople.fulfilled, (state, action) => {
        state.items = action.payload;
      })
      .addCase(createPerson.fulfilled, (state, action) => {
        state.addError = action.payload ? "" : "Could not add person";
      })
      .addCase(createPerson.rejected, (state) => {
        state.addError = "Could not add person";
      });
  },
});

export default peopleSlice.reducer;
