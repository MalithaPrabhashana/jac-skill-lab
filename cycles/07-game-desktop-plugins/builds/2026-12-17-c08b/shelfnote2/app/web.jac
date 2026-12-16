"""Shelfnote's pages start here: the style sheet, the key every call carries, and files dropped where nothing takes them.

A window that takes no drops leaves a dropped file to its page, which would otherwise show the file in place of itself.
"""

import "./styles.css";
import from js { JsNull }

def access_key -> str;
def carries_files(e: any) -> bool;
def refuse_files(e: any);

with entry {
    window.addEventListener("dragover", refuse_files);
    window.addEventListener("drop", refuse_files);
}
