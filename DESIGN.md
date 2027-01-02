# Mactos.id design

**Phase 04 candidate specification.** Update this file with the chosen identity after the direction review. Product scope is defined by the [PRD](docs/PRD.md). Research and screen states live in the [design research](docs/research/PHASE-04-DESIGN.md) and [baseline](docs/design/PHASE-04-BASELINE.md).

## Interaction rules

- Start every connection in view-only. Put the matching code, pending action and host identity in plain language before sharing. Require approval for control. Retain a reachable end action on both devices.
- Devices show name and availability as text. Use a clear Connect or Pair action and meaningful recovery. A revoked device uses a new invite.
- The viewer gives space to the Mac display. Group input mode, keyboard, fit/zoom and the connection state in a compact control surface. Expose a labeled reveal action so the controls do not depend on gestures.
- iPhone uses native navigation and safe areas. iPad adapts to window width, rotation and pointer use. macOS shows status and Stop Sharing in the utility and exposes useful menu bar shortcuts.
- Use SF Pro and familiar native actions. Reserve display typography and original illustrations for onboarding and guidance. Prefer a nontransparent toolbar fallback over unstable contrast. Verify label and symbol availability by OS.

## Review candidates

| Direction | Illustration placement | Palette and composition |
|---|---|---|
| A · Relay Ink | Large editorial headline with a middle spot-art frame. | Warm neutral and lavender with ink outlines. Open rows, generous margins. |
| B · Soft Orbit | Rounded upper art field. | Peach and slate blue accents. Friendly rounded surfaces and preview-led devices. |
| C · Signal Shapes | Cropped abstract field with offset typography. | Cobalt, cool lilac and restrained mint. Compact, structured scanning rhythm. |

The [Phase 04 review](docs/design/PHASE-04-REVIEW.md) compares five screens in light and dark mode for each direction. Relay Ink is the recommendation for its editorial welcome and quiet device and session surfaces. The palette, display fonts, icon and brand remain subject to approval. Figma uses fictional device and session data.

## Accessibility and motion checks

Use Dynamic Type in functional screens, group status with device name, ensure labels such as Disconnect and Stop Sharing are announceable, and preserve at least 44 pt hit targets on iPhone and iPad. Verify large text, assistive input, keyboard focus, horizontal and vertical safe areas, Reduce Motion and non-color status cues after the visual direction is approved. Remote content remains a visual stream. Do not imply VoiceOver can inspect every host window through the viewport. Keep onboarding motion optional and use a static fallback.
