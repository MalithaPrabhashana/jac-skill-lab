"""Which model answers, and the one line that says why it could not be used."""

import json;
import os;
import sys;
import from stdjac { ByError, CodecError }

def key_missing -> bool;
def model_name -> str;
def trouble(e: Exception) -> str;
def api_message(text: str) -> str;
def one_line(text: str, most: int = 200) -> str;
