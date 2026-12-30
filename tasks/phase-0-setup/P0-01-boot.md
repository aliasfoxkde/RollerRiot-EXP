# P0-01: Empty main scene boots

**Create or edit only:** `src/view/main.tscn`, `src/view/main.gd`

**Acceptance tests (locked, read them first):** `tests/test_boot.gd`

## Goal
The project opens with an empty 3D scene.

## Steps
1. Create `src/view/main.gd` containing exactly `extends Node3D`.
2. Create `src/view/main.tscn` with this content:

```
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://src/view/main.gd" id="1"]

[node name="Main" type="Node3D"]
script = ExtResource("1")
```

`project.godot` already lists every input action. Do not edit it.

## Done when

1. `python tools/rr.py check P0-01` prints `PASS P0-01`.
2. Run `python tools/rr.py done P0-01`, then commit.
