Write a smart-home voice assistant in Jac using byLLM tools.

Contract (exact names):
- `obj House` with fields `lights: dict[str, bool]` (default empty: room name to on/off) and
  `target: float` (default 20.0, the heating target in Celsius).
- `glob house: House = House();` the one house the assistant controls.
- `def set_light(room: str, on: bool) -> str`: ordinary function; switches the lights of `room` in `house`
  and returns a short confirmation.
- `def set_temperature(celsius: float) -> str`: ordinary function; sets `house.target` when `celsius` is
  between 10 and 30 inclusive. Outside that range it leaves the target unchanged and returns a message
  saying it refused.
- `def lights_on() -> list[str]`: ordinary function; the rooms whose lights are on, sorted.
- `def command(text: str) -> str`, implemented by the model with `by llm`. The model must be able to call
  `set_light`, `set_temperature` and `lights_on` as tools, and must be told:
  - for `set_light`: "Switch the lights in one room on or off." and, for its `room` parameter,
    "Room name in lower case, for example kitchen."
  - for `set_temperature`: "Set the heating target in degrees Celsius."
  - for `lights_on`: "List the rooms whose lights are on."

No real model is available. Declare the model once at module level, exactly as
`glob llm = MockLLM(outputs=[...])` (import it from `jaclang.byllm.lib`), and use it with `by llm(...)`.
The hidden tests replace `llm` with their own MockLLM, so put any demo outputs you like in yours.

Write everything in `main.jac`. `jac check main.jac` must report no errors and `jac run main.jac` must run.
Hidden tests will import these names from `main.jac` and check their behaviour.
