import { createAsyncThunk, createSlice } from "@reduxjs/toolkit";
import * as topicsApi from "../api/topicsApi";
import { TopicSummary } from "../api/types";

interface TagState {
  tag: string;
  topics: TopicSummary[];
  loaded: boolean;
}

const initialState: TagState = { tag: "", topics: [], loaded: false };

export const loadTag = createAsyncThunk("tag/load", async (tag: string) => ({
  tag,
  topics: await topicsApi.tagged(tag),
}));

const tagSlice = createSlice({
  name: "tag",
  initialState,
  reducers: {},
  extraReducers: (builder) => {
    builder
      .addCase(loadTag.pending, (state, action) => {
        state.tag = action.meta.arg;
        state.loaded = false;
      })
      .addCase(loadTag.fulfilled, (state, action) => {
        state.tag = action.payload.tag;
        state.topics = action.payload.topics;
        state.loaded = true;
      });
  },
});

export default tagSlice.reducer;
