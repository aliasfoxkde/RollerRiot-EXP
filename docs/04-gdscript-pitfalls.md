# GDScript 4 pitfalls (read before writing code)

- Indent with **tabs**.
- `pass` is a keyword. Do not name anything `pass`.
- A runtime error does not stop the program: the function just returns early. Always read the output for `SCRIPT ERROR`.
- `var x := value` needs a value with a known type. Elements of untyped arrays and dictionaries are untyped: write `var s: SkaterState = skaters[i]` and `var d: float = ...`, not `:=`.
- `Vector2` is copied by value; `RefCounted` objects and arrays are shared by reference.
- Integer division drops the remainder: `5 / 2 == 2`. Use `2.0`.
- Use `absf`, `maxf`, `minf`, `clampf`, `signf` for floats.
- `vector.normalized()` of zero is zero. Check length when direction matters.
- Godot 4 names: `await` (not `yield`), `@onready`, `@export`, `signal.connect(callable)`, `instantiate()`, `Node3D` (not `Spatial`), `CharacterBody3D` (not `KinematicBody`).
- `class_name X` makes X global after an import; `rr.py check` imports for you.
- `AudioStreamPlayer` has no position. `AudioStreamPlayer3D` does.
- Set `node.name` before `add_child`.
- `look_at` needs the node inside the tree.
- If you are not sure a method exists, write a tiny script that calls it, run it, and read the error.
