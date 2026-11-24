import { createAsyncThunk, createSlice } from "@reduxjs/toolkit";
import * as pathsApi from "../api/pathsApi";
import { TopicSummary } from "../api/types";

interface ReadyState {
  items: TopicSummary[];
  loaded: boolean;
}

const initialState: ReadyState = { items: [], loaded: false };

export const loadReady = createAsyncThunk("ready/load", () => pathsApi.ready());

const readySlice = createSlice({
  name: "ready",
  initialState,
  reducers: {},
  extraReducers: (builder) => {
    builder
      .addCase(loadReady.pending, (state) => {
        state.loaded = false;
      })
      .addCase(loadReady.fulfilled, (state, action) => {
        state.items = action.payload;
        state.loaded = true;
      });
  },
});

export default readySlice.reducer;
