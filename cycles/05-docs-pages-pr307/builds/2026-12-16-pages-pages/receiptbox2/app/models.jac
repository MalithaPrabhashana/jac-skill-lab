"""Which model is asked and where, and why it cannot be used when it cannot: no key, a wrong key, no network, a bad reply."""

import json;
import os;
import re;
import from stdjac { ByError }

glob MODEL: str = "";

obj ModelError(Exception) {
    has kind: str,
        detail: str;

    def __str__ -> str;
}

def use_model(model: str, server: str);
def model_ready;
def model_error(e: ByError) -> ModelError;
def api_message(body: str) -> str;
def first_line(text: str, most: int = 160) -> str;
