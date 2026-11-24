import { createAsyncThunk, createSlice } from "@reduxjs/toolkit";
import * as topicsApi from "../api/topicsApi";
import { TopicSummary } from "../api/types";
import { parseHours, splitTags } from "./lookup";

interface TopicsState {
  items: TopicSummary[];
  error: string;
}

const initialState: TopicsState = { items: [], error: "" };

export const loadTopics = createAsyncThunk("topics/load", () => topicsApi.listTopics());

export interface NewTopic {
  name: string;
  summary: string;
  hours: string;
  tags: string;
}

export const createTopic = createAsyncThunk(
  "topics/create",
  async (form: NewTopic, { dispatch, rejectWithValue }) => {
    const made = await topicsApi.addTopic(form.name, form.summary, parseHours(form.hours), splitTags(form.tags));
    if (!made) return rejectWithValue("Could not add topic");
    await dispatch(loadTopics());
    return made;
  },
);

const topicsSlice = createSlice({
  name: "topics",
  initialState,
  reducers: {},
  extraReducers: (builder) => {
    builder
      .addCase(loadTopics.fulfilled, (state, action) => {
        state.items = action.payload;
      })
      .addCase(createTopic.fulfilled, (state) => {
        state.error = "";
      })
      .addCase(createTopic.rejected, (state, action) => {
        state.error = (action.payload as string) ?? "Could not add topic";
      });
  },
});

export default topicsSlice.reducer;
