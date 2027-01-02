# Phase 04 remote desktop baseline

The owner's revised Phase 04 brief supersedes the earlier product and visual directions. Use the [PRD](../PRD.md), [roadmap](../ROADMAP.md), [research](../research/PHASE-04-DESIGN.md) and [direction review](PHASE-04-REVIEW.md) as the active references. The [superseded baseline](../archive/PHASE-04-SUPERSEDED.md) and the Figma Archive preserve the previous work.

## Information architecture

- iPhone and iPad use Devices and Settings as stable destinations. The remote viewer opens as a session surface. A session status stays visible when tools collapse.
- Mac Companion uses Devices, Permissions and Current session. The menu bar can provide status and a shortcut to the session. The main UI also exposes Stop Sharing.
- Device rows show name, availability and next action. The viewer uses Screen Fit by default. Offer a labeled way to reveal the controls, and keep the exit reachable with VoiceOver and keyboard.

## Session flow

```mermaid
flowchart LR
  A["Devices"] --> B["Find or scan a Mac"]
  B --> C["Compare the matching code"]
  C -->|"Owner confirms"| D["View-only session"]
  C -->|"Denied, expired or mismatch"| R["Fresh invite"]
  D -->|"Owner allows control"| E["iPhone or iPad enables input"]
  E --> F["Trackpad, touch or keyboard"]
  D -->|"Network lost"| G["Reconnect and re-authenticate"]
  F -->|"Network lost"| G
  G -->|"Trust valid"| D
  G -->|"Trust expired or revoked"| R
  D -->|"Stop or disconnect"| H["Clear preview and end"]
  F -->|"Stop or revoke"| H
```

Use discovery and pairing feedback that states who acts next. For Camera, Local Network, Screen Recording and Accessibility, explain why the requested permission matters and show a way to recover from denial. System input is planned. Do not request Accessibility in the existing PoC.

## Required screen states

| Surface | States |
|---|---|
| Devices | Empty, scanning, trusted and available, offline, permission denied, discovery error |
| Pairing | Companion missing, QR scan, compare code, Mac decision pending, expired, mismatch, authentication failed |
| Remote viewer | Connecting, view-only, control enabled, reconnecting, disconnected, unsupported display or stale stream |
| Mac Companion | Setup, permissions incomplete, discovered devices, incoming request, active capture with named viewer, stopped, revoked |
| Settings | Trusted devices, input and display preferences, recovery guidance |
| iPad | Compact window shows one destination at a time. Regular width can show device list and detail. Active viewer uses the available screen and safe areas. |

Preserve default view-only, explicit control permission and hold/release rules for input. The physical tests support a dummy window and single-session invite. See the [PoC report](../qa/POC-REPORT.md).

## Illustration handoff

On the Figma Visual Exploration page, place grouped vectors in **Illustration drop-off**. Each direction has a **368 × 256** frame. A transparent background helps the same artwork fit light and dark screens. For Relay Ink, leave space around the line artwork so it can sit beside the headline. For Soft Orbit, use a composition that fits completely inside the rounded art field. For Signal Shapes, place the key forms away from the crop edges. The owner can submit just the art for the selected direction. The wireframes and direction boards use labeled placements. Fit and check the supplied artwork in both modes during the next round.
