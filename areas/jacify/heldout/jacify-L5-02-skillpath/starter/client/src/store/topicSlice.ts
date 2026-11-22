import { createAsyncThunk, createSlice } from "@reduxjs/toolkit";
import * as aiApi from "../api/aiApi";
import * as pathsApi from "../api/pathsApi";
import * as topicsApi from "../api/topicsApi";
import { Plan, TopicView } from "../api/types";
import { findTopicByName } from "./lookup";

// The topic page shows prerequisites up to this many steps away.
export const NEAR_DEPTH = 2;

interface TopicState {
  view: TopicView | null;
  near: string[];
  order: string[];
  related: string[];
  plan: Plan | null;
  planMissing: boolean;
  prereqError: string;
  resourceError: string;
}

const initialState: TopicState = {
  view: null,
  near: [],
  order: [],
  related: [],
  plan: null,
  planMissing: false,
  prereqError: "",
  resourceError: "",
};

export const loadTopic = createAsyncThunk("topic/load", async (id: string) => {
  const [view, near, order, related] = await Promise.all([
    topicsApi.getTopic(id),
    pathsApi.prerequisites(id, NEAR_DEPTH),
    pathsApi.studyOrder(id),
    pathsApi.related(id),
  ]);
  return { view, near, order, related };
});

export const addPrerequisiteByName = createAsyncThunk(
  "topic/addPrerequisite",
  async ({ id, name }: { id: string; name: string }, { dispatch, rejectWithValue }) => {
    const target = await findTopicByName(name);
    if (!target) return rejectWithValue("No such topic");
    if (!(await pathsApi.addPrerequisite(id, target.id))) return rejectWithValue("Could not add prerequisite");
    await dispatch(loadTopic(id));
  },
);

export const toggleLearned = createAsyncThunk(
  "topic/toggleLearned",
  async ({ id, learned }: { id: string; learned: boolean }, { dispatch }) => {
    await topicsApi.setLearned(id, learned);
    await dispatch(loadTopic(id));
  },
);

export const addResource = createAsyncThunk(
  "topic/addResource",
  async ({ id, title, url }: { id: string; title: string; url: string }, { dispatch, rejectWithValue }) => {
    if (!(await topicsApi.addResource(id, title, url))) return rejectWithValue("Could not add resource");
    await dispatch(loadTopic(id));
  },
);

export const makePlan = createAsyncThunk("topic/plan", (id: string) => aiApi.studyPlan(id));

export const deleteTopic = createAsyncThunk("topic/delete", (id: string) => topicsApi.removeTopic(id));

const topicSlice = createSlice({
  name: "topic",
  initialState,
  reducers: {
    resetTopic() {
      return initialState;
    },
  },
  extraReducers: (builder) => {
    builder
      .addCase(loadTopic.fulfilled, (state, action) => {
        state.view = action.payload.view;
        state.near = action.payload.near;
        state.order = action.payload.order;
        state.related = action.payload.related;
      })
      .addCase(addPrerequisiteByName.fulfilled, (state) => {
        state.prereqError = "";
      })
      .addCase(addPrerequisiteByName.rejected, (state, action) => {
        state.prereqError = (action.payload as string) ?? "";
      })
      .addCase(addResource.fulfilled, (state) => {
        state.resourceError = "";
      })
      .addCase(addResource.rejected, (state, action) => {
        state.resourceError = (action.payload as string) ?? "";
      })
      .addCase(makePlan.pending, (state) => {
        state.plan = null;
        state.planMissing = false;
      })
      .addCase(makePlan.fulfilled, (state, action) => {
        state.plan = action.payload;
        state.planMissing = action.payload === null;
      });
  },
});

export const { resetTopic } = topicSlice.actions;
export default topicSlice.reducer;
