import asyncio;
import from "cytoscape" { default as cytoscape }

glob KIND_LABEL: dict[str, str] = {
    "prerequisite_of": "prerequisite of",
    "part_of": "part of",
    "related_to": "related to",
};

def css_var(name: str) -> str;

def map_style -> list[dict[str, any]];

def map_elements(g: GraphData) -> list[dict[str, any]];

def band_color_hex(b: str) -> str;

def ConceptPanel(courseId: str, detail: ConceptDetail, onPick: any, onClose: any) -> JsxElement;

def MapTab(courseId: str) -> JsxElement;
