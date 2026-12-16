"""What Receiptbox reports when it cannot do what was asked: a wrong name or file, or a model it cannot use."""

import os;
import re;

class Refused(Exception) {}

class ModelTrouble(Exception) {}

def has_key -> bool;

def local_server -> str;

def check_key;

def status_of(message: str) -> int;

def model_trouble(message: str) -> str;
