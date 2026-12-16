"""The garden as text: what the plain commands print and what the assistant's tools give back."""

def beds_text -> str;
def plants_text -> str;
def pairs_text(plant_name: str = "") -> str;
def plantings_text(bed_name: str = "") -> str;
def water_text -> str;
def harvest_text -> str;
def fits_text(bed_name: str) -> str;
def companions_text(plant_name: str) -> str;
def affected_text(plant_name: str, bed_name: str = "") -> str;
