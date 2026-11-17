Build a small geometry module in Jac that keeps declarations and implementations in separate files:
- `shapes/shape.jac` declares `obj Shape` with abstract-like methods `area()` and `perimeter()`, and
  `obj Circle`, `obj Rect` and `obj Triangle` that inherit from it. Only declarations here: fields and
  method signatures.
- The method bodies live in an implementation file next to it in the same `shapes/` folder.
- `shapes/compare.jac`: a function that returns the shape with the largest area from a list.
- `tests/test_shapes.jac`: tests for areas, perimeters and the largest-area function, run with
  `jac test tests/test_shapes.jac`.
- `main.jac`: prints the area and perimeter of a few shapes and the largest one.

`jac check .` must report no errors, `jac run main.jac` must run, and `jac test tests/test_shapes.jac`
must pass.
