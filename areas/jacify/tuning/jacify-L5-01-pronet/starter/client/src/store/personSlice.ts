import { createAsyncThunk, createSlice } from "@reduxjs/toolkit";
import * as peopleApi from "../api/peopleApi";
import { PersonView, PostView } from "../api/types";
import { findPersonByName } from "./lookup";

interface PersonState {
  view: PersonView | null;
  suggested: string[];
  posts: PostView[];
  error: string;
}

const initialState: PersonState = { view: null, suggested: [], posts: [], error: "" };

export const loadPerson = createAsyncThunk("person/load", async (id: string) => {
  const [view, suggested, posts] = await Promise.all([
    peopleApi.getPerson(id),
    peopleApi.suggestions(id),
    peopleApi.feed(id),
  ]);
  return { view, suggested, posts };
});

export const connectByName = createAsyncThunk(
  "person/connectByName",
  async ({ id, name }: { id: string; name: string }, { dispatch, rejectWithValue }) => {
    const target = await findPersonByName(name);
    if (!target) return rejectWithValue("No such person");
    await peopleApi.connect(id, target.id);
    await dispatch(loadPerson(id));
  },
);

export const saveJob = createAsyncThunk(
  "person/saveJob",
  async ({ id, company, title }: { id: string; company: string; title: string }, { dispatch }) => {
    await peopleApi.setJob(id, company, title);
    await dispatch(loadPerson(id));
  },
);

export const writePost = createAsyncThunk("person/writePost", async ({ id, text }: { id: string; text: string }) => {
  await peopleApi.addPost(id, text);
});

export const deletePerson = createAsyncThunk("person/delete", (id: string) => peopleApi.removePerson(id));

const personSlice = createSlice({
  name: "person",
  initialState,
  reducers: {
    resetPerson() {
      return initialState;
    },
  },
  extraReducers: (builder) => {
    builder
      .addCase(loadPerson.fulfilled, (state, action) => {
        state.view = action.payload.view;
        state.suggested = action.payload.suggested;
        state.posts = action.payload.posts;
      })
      .addCase(connectByName.fulfilled, (state) => {
        state.error = "";
      })
      .addCase(connectByName.rejected, (state, action) => {
        state.error = (action.payload as string) ?? "";
      });
  },
});

export const { resetPerson } = personSlice.actions;
export default personSlice.reducer;
