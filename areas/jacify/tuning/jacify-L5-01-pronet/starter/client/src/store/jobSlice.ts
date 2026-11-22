import { createAsyncThunk, createSlice } from "@reduxjs/toolkit";
import * as jobsApi from "../api/jobsApi";
import { Fit, JobView } from "../api/types";
import { findPersonByName } from "./lookup";

interface JobState {
  view: JobView | null;
  fit: Fit | null;
  error: string;
}

const initialState: JobState = { view: null, fit: null, error: "" };

export const loadJob = createAsyncThunk("job/load", (id: string) => jobsApi.getJob(id));

export const checkFit = createAsyncThunk(
  "job/checkFit",
  async ({ jobId, candidate }: { jobId: string; candidate: string }, { rejectWithValue }) => {
    const person = await findPersonByName(candidate);
    if (!person) return rejectWithValue("No such person");
    return jobsApi.jobFit(jobId, person.id);
  },
);

const jobSlice = createSlice({
  name: "job",
  initialState,
  reducers: {
    resetJob() {
      return initialState;
    },
  },
  extraReducers: (builder) => {
    builder
      .addCase(loadJob.fulfilled, (state, action) => {
        state.view = action.payload;
      })
      .addCase(checkFit.fulfilled, (state, action) => {
        state.error = "";
        state.fit = action.payload;
      })
      .addCase(checkFit.rejected, (state, action) => {
        state.fit = null;
        state.error = (action.payload as string) ?? "";
      });
  },
});

export const { resetJob } = jobSlice.actions;
export default jobSlice.reducer;
