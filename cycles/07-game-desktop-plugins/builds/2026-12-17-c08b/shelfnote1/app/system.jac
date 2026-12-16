"""Opening a kept file in the app the system has for it: open on macOS, xdg-open on Linux, start on Windows."""

import os;
import subprocess;
import sys;

def open_command(path: str, platform: str) -> list[str];

def open_in_system(path: str);
