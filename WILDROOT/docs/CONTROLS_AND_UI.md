# WILDROOT — Mobile Controls and UI Specification

## Design target
Landscape orientation first. Keep the play area visible and avoid covering the character or nearby interactables. UI must scale across phone aspect ratios.

## Gameplay HUD
- Top-left: compact health, hunger, thirst and stamina indicators.
- Top-center: compass direction and small location/temperature hint.
- Top-right: pause button and minimap toggle.
- Bottom-left: virtual movement joystick.
- Bottom-right: context action, jump, crouch and run controls.
- Inventory and map open as full-screen panels with a clear close button.
- Interaction prompt appears only when an interactable is in range.

## Input actions to add in Project Settings > Input Map
- move_left: A / Left Arrow
- move_right: D / Right Arrow
- move_forward: W / Up Arrow
- move_back: S / Down Arrow
- jump: Space
- interact: E
- sprint: Shift
- crouch: Ctrl
- inventory: I
- pause: Escape

Mobile virtual controls must call the same gameplay actions; do not create separate movement logic for touch.

## Visual direction
- Dark translucent panels with high-contrast light text.
- Use simple icons and short labels.
- Keep critical survival indicators readable at phone size.
- Provide UI scale, sensitivity and graphics settings.
- Do not rely on color alone; pair meters with icons or numbers.

## Accessibility and safety
- Adjustable camera sensitivity.
- Optional hold/toggle sprint.
- Remappable keyboard controls for PC.
- Touch targets should be comfortably sized.
- Avoid flashing effects.

## Status
This document is a specification only. The HUD scenes and touch-control scripts have not yet been implemented or tested.
