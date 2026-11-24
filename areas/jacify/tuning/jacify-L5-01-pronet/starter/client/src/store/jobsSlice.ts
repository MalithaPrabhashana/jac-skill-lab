import { createAsyncThunk, createSlice } from "@reduxjs/toolkit";
import { loggedOut } from "./authSlice";
import * as jobsApi from "../api/jobsApi";
import { JobSummary } from "../api/types";

interface JobsState {
  items: JobSummary[];
  addError: string;
}

const initialState: JobsState = { items: [], addError: "" };

export const fetchJobs = createAsyncThunk("jobs/fetch", () => jobsApi.listJobs());

export const createJob = createAsyncThunk(
  "jobs/create",
  async (input: { title: string; company: string; description: string }, { dispatch }) => {
    const made = await jobsApi.addJob(input.title, input.company, input.description);
    if (made) await dispatch(fetchJobs());
    return made;
  },
);

const jobsSlice = createSlice({
  name: "jobs",
  initialState,
  reducers: {},
  extraReducers: (builder) => {
    builder
      .addCase(loggedOut, () => initialState)
      .addCase(fetchJobs.fulfilled, (state, action) => {
        state.items = action.payload;
      })
      .addCase(createJob.fulfilled, (state, action) => {
        state.addError = action.payload ? "" : "Could not add job";
      })
      .addCase(createJob.rejected, (state) => {
        state.addError = "Could not add job";
      });
  },
});

export default jobsSlice.reducer;
