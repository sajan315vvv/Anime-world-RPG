# WILDROOT — Mobile Touch Controls

## Implemented in this milestone

- A responsive left-side virtual joystick drives the existing movement actions.
- Right-side buttons trigger Jump, Use/Interact, and Run.
- The controls support separate touch fingers for movement and an action button.
- Releasing a finger releases its corresponding virtual input.
- Keyboard input remains available through the existing Input Map.

## Files

- `scenes/touch_controls.tscn`: full-screen transparent Control overlay.
- `scripts/touch_controls.gd`: touch tracking, joystick direction, button hit areas, and drawing.
- `scenes/main.tscn`: instances the touch overlay with the Player and HUD.

## Current limitations

- These controls are implemented in source but have not been run in Godot on a device.
- Button positions and joystick size may need tuning for very small screens or unusual aspect ratios.
- Camera look/drag, crouch, map, and inventory panel controls are not implemented yet.
- The Use button calls the existing `interact` input action; the player currently uses it to harvest a resource node in front of the camera.

## Verification checklist

1. Confirm all scene resource paths exist.
2. Confirm the main scene resource count matches its external and sub-resources.
3. Confirm the Input Map contains the four movement actions plus jump, interact, and sprint.
4. Run a real Android touch test before calling the controls device-tested.
