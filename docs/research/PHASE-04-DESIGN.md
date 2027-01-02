# Phase 04 design research

Reviewed 2027-01-02 UTC. This records source observations, design implications and test hypotheses. No participant sessions were conducted. The three reference images were not available in the workspace. The comparison uses the descriptions the owner supplied.

## Official Apple guidance

| Source | Relevance to Mactos.id |
|---|---|
| [Apple Developer Design](https://developer.apple.com/design/) and [HIG](https://developer.apple.com/design/human-interface-guidelines.md) | Build around recognizable platform controls, content hierarchy and semantic state. Use native navigation and consent sheets. |
| [Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility.md), [Typography](https://developer.apple.com/design/human-interface-guidelines/typography.md) and [Layout](https://developer.apple.com/design/human-interface-guidelines/layout.md) | Target 44 × 44 pt for iPhone/iPad actions. Scale type in native controls, group meaningful VoiceOver elements, retain visible focus and support compact to regular-width reflow. Pair color with text. |
| [Materials](https://developer.apple.com/design/human-interface-guidelines/materials.md) and [App icons](https://developer.apple.com/design/human-interface-guidelines/app-icons.md) | Keep materials in the control layer. Provide an opaque or standard-material fallback for legibility. Use an original icon with clean silhouettes and clear small-size recognition. |
| [Design resources](https://developer.apple.com/design/resources/) | Use native UI kits and device guides in Figma. SF Symbols and Icon Composer support platform-native actions and icon export. Brand artwork remains original. |
| [Meet Liquid Glass](https://developer.apple.com/videos/play/wwdc2025/219/) and [Get to know the new design system](https://developer.apple.com/videos/play/wwdc2025/356/) | Use glass sparingly on the viewer's control layer. Content stays visually dominant. Use adaptive regular glass where available and favor standard materials where live content affects contrast. |
| [App icons](https://developer.apple.com/videos/play/wwdc2025/220/) and [Icon Composer](https://developer.apple.com/videos/play/wwdc2025/361/) | Prototype a simple mark, then audit layered icon variants and legibility at small sizes. |
| [Design foundations](https://developer.apple.com/videos/play/wwdc2025/359/) and [Elevate your iPad app](https://developer.apple.com/videos/play/wwdc2025/208/) | Establish principles and flow before locked styling. Use iPad resizing, adaptive navigation and pointer/keyboard access. Design the viewer to fill the current window. |
| [Xcode support](https://developer.apple.com/xcode/system-requirements/) | Phase 03 preflight used Xcode 27.3 on macOS 27.3.1 and iOS 27.3. The Xcode project still declares macOS 14 and iOS/iPadOS 17. New 26-era glass APIs need availability guards plus a standard or solid material on earlier OS releases. The minimum supported OS for release remains a product decision. |

The Apple Design page, HIG/resources, HIG articles above and video transcript sections were accessible. VoiceOver order, Dynamic Type and Reduce Motion require further checks on working builds.

## Community references and visual descriptions

| Source | Principle retained | Application |
|---|---|---|
| [Apple DESIGN.md](https://github.com/VoltAgent/awesome-design-md/blob/main/design-md/apple/DESIGN.md) | Large headlines, clean product emphasis and light/dark contrast. | Use editorial display type on onboarding only. Keep the viewport visually dominant. |
| [Notion iOS DESIGN.md](https://github.com/Meliwat/awesome-ios-design-md/blob/main/design-md/productivity/notion/DESIGN.md) | Content-first layout and selective chrome. | Use grouped device and permissions rows with room to scan names and status. |
| [Notion website DESIGN.md](https://github.com/VoltAgent/awesome-design-md/blob/main/design-md/notion/DESIGN.md) | Simple contrast and approachable illustrations. | Support the onboarding story through spot art. Functional screens rely on regular UI. |
| Owner reference 01, described | Monochrome hand-drawn lines, selective pastel, whitespace and pill actions. | Relay Ink. Editorial onboarding and a clean device list. |
| Owner reference 02, described | Friendly polished forms, rounded shapes and clear hierarchy. | Soft Orbit. Illustration-first onboarding and warm device previews. |
| Owner reference 03, described | Abstract visual storytelling, open layout and restrained contrasting accents. | Signal Shapes. Asymmetric onboarding crop and compact device rows. |

Community documents are descriptive inspiration. Do not carry over their palette values, branding, paywalls or sign-in. The owner creates original vector artwork. The owner-provided S.O.L. file was inspected read-only. Its separation of research, strategy, wireframes, foundations, components, per-device screens and handoff informed the page hierarchy. No S.O.L. artwork or components were imported.

## Market context and feature gaps

| Product | Observed public positioning or feature | Design implication, not a measured advantage |
|---|---|---|
| [Screens](https://edovia.com/en/screens/) | Apple platforms, view-only mode, multiple connections, privacy features and Tailscale/Meshnet guidance. | View-only and private networking already exist in market offerings. Differentiate through a clear local connection flow and observable owner consent. |
| [Jump Desktop](https://apps.apple.com/us/app/jump-desktop-rdp-vnc-fluid/id364876095) | Apple mobile listing for RDP, VNC and Fluid remote desktop. | Set user expectations around keyboard, pointer and session display. Treat protocol breadth as an intentional difference in scope. |
| [RustDesk](https://github.com/rustdesk/rustdesk) | Open-source remote desktop with self-hosting. | Open source alone does not establish a gap. Test whether native owner approval and LAN-first setup reduce friction for the target user. |

### Proto-personas and test hypotheses

- A Mac owner moving between rooms wants to open an already running application from the phone. Test whether the owner can correctly identify the Mac, start view-only and find Disconnect without coaching.
- An iPad user working away from the desk needs a legible frame and keyboard or pointer controls. Test portrait, landscape and compact windows. Measure tool reachability and viewport area.
- A privacy-conscious host wants to know who can view or control the display. Test matching-code comprehension, trusted-device revocation and finding Stop Sharing in one action.

Phase 03 observations support the need to distinguish host consent, client opt-in, and actual input. No new participant counts, performance or market figures are inferred. See the [PoC report](../qa/POC-REPORT.md).
