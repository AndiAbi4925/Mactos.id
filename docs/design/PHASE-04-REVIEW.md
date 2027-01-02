# Phase 04 visual direction review

2027-01-02 UTC. Direction approval pending. The current Figma draft is for native remote desktop from iPhone and iPad to the owner's Mac. Device names, sample codes and Mac screen content are illustrative.

## Comparison

| Candidate | Main distinction | Trade-off |
|---|---|---|
| A · Relay Ink | Warm neutral surfaces, lavender actions, editorial serif on the welcome screen and open device rows. A line illustration can carry the product story without extending to the viewer. | Device rows rely on name and status for recognition. Verify editorial type wrapping at large text sizes. |
| B · Soft Orbit | Rounded fields, peach accents and illustration-first onboarding. The available Mac has a larger preview area. | The larger preview requires more vertical space on a small phone. Validate the list and actions with more trusted devices and larger text. |
| C · Signal Shapes | Cool cobalt, offset blocks and a more compact device list. An abstract crop can add character to the welcome without changing session controls. | Saturated blocks may compete with device status. Verify the art crop and the hierarchy of status and controls in dark mode. |

Recommend **A · Relay Ink**. It gives the owner a clear space for illustration and keeps Devices easy to scan. Each direction retains a display-first viewer, explicit Disconnect and visible Stop Sharing. SF Pro stays the functional typeface. Display typography and asset licensing need review if a candidate advances.

## Editable review index

| Page or board | Figma node |
|---|---|
| 00 · Overview and Index | `16:74` |
| 01 · Research | `16:124` |
| 02 · Strategy and User Flows | `16:174` |
| 03 · Core Wireframes | `17:74` |
| 04 · Relay Ink | `14:74` |
| 04 · Soft Orbit | `14:392` |
| 04 · Signal Shapes | `14:712` |
| 04 · Illustration drop-off | `12:74` |
| 04 · Reference and palette study | `18:83` |
| 15 · Archive | `0:1` |

All three boards cover onboarding, Devices, pairing confirmation, an iPad viewer and Mac Companion in both modes. The macOS panel illustrates view-only, while the iPad viewer illustrates control enabled. The Archive retains the previous Apple × Notion board and earlier wireflow. See [research and sources](../research/PHASE-04-DESIGN.md) and the [baseline](PHASE-04-BASELINE.md) for security and recovery behavior.

## Verification and next gate

- **PASS** · Compared 30 editable direction frames and exported the three comparisons as PNG. Added an editable core flow wireframe for iPhone, iPad and Mac.
- **PASS** · Spot-checked 24 pairs across both modes for body, secondary, matching-code and primary-action text. Lowest sampled contrast was 6.45:1. This check covers the sampled colors only.
- **NOT TESTED** · VoiceOver focus, Dynamic Type reflow, Reduce Motion, adaptive layouts on devices and usability with participants. The research used the owner's written visual directions because the three images were unavailable in the workspace.
- **Pending owner input** · Select A, B or C. Group any supplied vectors in a 368 × 256 transparent frame in Illustration drop-off. The brand, foundation, component, per-device, prototype, motion, accessibility and handoff pages follow direction approval. Phase 05 has a separate gate.
