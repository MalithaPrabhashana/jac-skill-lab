"""How the garden and the answers to its questions are written out for the terminal."""

def show_beds(beds: list[BedView]) -> str;

def show_plants(plants: list[PlantView]) -> str;

def show_pairs(pairs: list[PairView]) -> str;

def show_water(due: list[WaterDue]) -> str;

def show_harvest(ready: list[HarvestDue]) -> str;

def show_fit(fit: BedFit) -> str;

def show_affected(plant_name: str, hit: list[PlantingView]) -> str;
