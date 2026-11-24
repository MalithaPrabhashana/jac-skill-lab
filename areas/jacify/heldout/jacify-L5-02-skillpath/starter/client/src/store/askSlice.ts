import { createAsyncThunk, createSlice } from "@reduxjs/toolkit";
import * as aiApi from "../api/aiApi";

interface AskState {
  answer: string;
  pending: boolean;
}

const initialState: AskState = { answer: "", pending: false };

export const askQuestion = createAsyncThunk("ask/question", (question: string) => aiApi.ask(question));

const askSlice = createSlice({
  name: "ask",
  initialState,
  reducers: {},
  extraReducers: (builder) => {
    builder
      .addCase(askQuestion.pending, (state) => {
        state.pending = true;
      })
      .addCase(askQuestion.fulfilled, (state, action) => {
        state.pending = false;
        state.answer = action.payload;
      })
      .addCase(askQuestion.rejected, (state) => {
        state.pending = false;
      });
  },
});

export default askSlice.reducer;
