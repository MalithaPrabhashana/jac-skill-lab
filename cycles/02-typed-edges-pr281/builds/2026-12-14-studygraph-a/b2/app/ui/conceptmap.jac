"""The Concept Map tab: every concept of a course as an interactive cmap coloured by mastery, with details."""

import from "cytoscape" { default as cytoscape }
import from "@jac/runtime" { Link, RemoteError }

glob BAND_COLORS: dict[str, str] = {"weak": "#e5484d", "learning": "#e9a23b", "strong": "#30a46c"};

glob KIND_LABELS: dict[str, str] = {
    "prerequisite_of": "prerequisite of",
    "part_of": "part of",
    "related_to": "related to",
};

def band_label(band: str) -> str;

def css_var(name: str, fallback: str) -> str;

def graph_elements(cmap: ConceptGraph) -> list[dict[str, any]];

def graph_style -> list[dict[str, any]];

def MasteryBar(mastery: float, band: str) -> JsxElement;

def ConceptMapTab(courseId: str) -> JsxElement;
