"""When the model cannot be used: no key, a wrong key, no network or a reply that does not fit, said in one line."""

import json;
import os;
import re;
import from stdjac { CodecError }

obj ModelUnusable(Exception) {}

def model_address -> str;

def has_key -> bool;

def ensure_model;

def api_message(text: str) -> str;

def model_problem(e: Exception) -> ModelUnusable;
