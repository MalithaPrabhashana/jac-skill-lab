"""Who answers for the model: the project's llm, or a stand-in with fixed answers; and why a model can't be used."""

import json;
import os;
import from stdjac {
    By,
    ByCall,
    ByStreams,
    ByEvent,
    ByEventKind,
    ByEnd,
    ByError,
    ByTool,
    CodecError,
    Message,
}
import from llm.contract { Part, PartKind }

obj Step {
    has tool: str = "",
        args: dict[str, any] = {},
        text: str = "";
}

obj StandIn(By, ByStreams) {
    has answers: list[any] = [],
        turns: list[list[Step]] = [],
        failure: str = "",
        asked: list[ByCall] = [],
        tools: list[ByTool] = [],
        conversation: list[Message] = [],
        results: list[str] = [];

    def invoke(call: ByCall) -> any;

    def stream(call: ByCall) -> Iterator[ByEvent];
}

glob stand_in: StandIn | None = None;

def use_stand_in(s: StandIn | None);

def answerer -> dyn By;

def talker(tools: list[ByTool], conversation: list[Message]) -> dyn ByStreams;

def model_address -> str;

def model_problem -> str;

def api_message(text: str) -> str;

def photo_refused(e: Exception) -> bool;

def trouble(e: Exception) -> str;
