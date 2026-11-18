Build a small unit converter in Jac, split over two files.
- `converters.jac` holds the conversion functions: Celsius to Fahrenheit and back, kilometres to miles
  and back, and kilograms to pounds and back. It also holds an `obj Reading` with a value and a unit name,
  and a function that converts a `Reading` to the other unit of its pair.
- `main.jac` imports what it needs from `converters.jac` and prints a short table converting a few
  readings.

`jac check .` must report no errors and `jac run main.jac` must run and print the table.
