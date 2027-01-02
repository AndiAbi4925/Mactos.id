# Phase 04 design baseline

Approved product decisions and physical test findings from the Phase 03 checkpoint at `665681b`. Use this baseline to review the Phase 04 brief and plan the first Figma pass.

## Navigation and consent

| Area | Confirmed direction | Key states to cover |
|---|---|---|
| Mac | Screen-first session with view-only as the starting state and trackpad as the default control mode. | Unpaired, awaiting approval, view-only, control requested, control enabled, revoked, disconnected and unavailable. |
| Mac Companion | The host shows session status and gives the owner a visible way to stop sharing. | No active session, one pending invite, viewing, control allowed and session ended. |
| Agent Desk | A unified session list with provider, workspace and session context. Observation and response require separate permissions. | Available, missing sign-in or installation, no sessions, running, awaiting an actionable approval, failed, quota limited, unknown and unsupported. |
| Settings | Access to device and session permissions without losing the user's context. | Pairing and trust status, revocation, Local Network or camera permission, and recoverable errors. |

[Approved product decisions](../../DECISIONS.md) · [Phase 03 results](../qa/POC-REPORT.md)

## First flow for design review

```mermaid
flowchart LR
    A[Scan private invite] --> B[Compare codes on both devices]
    B -->|Mac confirms| C[View-only stream]
    B -->|Mismatch or expiry| G[Return to invite screen]
    C -->|Mac grants control| D[iPhone can enable control]
    D -->|iPhone enables control| E[Controls ready]
    C -->|Stop Sharing| F[Session ends and preview clears]
    E -->|Revoke or stop| F
    F --> G
```

This describes the one-session PoC flow. Persistent trust and reconnect need separate design and security review.

| Step observed during testing | Question for the first design review | What to check in a walkthrough |
|---|---|---|
| The owner looked for the Mac's control button while the pairing code was still pending. | Can both devices show who needs to confirm, and where? | While comparing codes, the test participant identifies the next action on the Mac and sees no control available. |
| The owner enabled control on the iPhone and expected the counter to change. | Does the UI distinguish granting permission, enabling control and actually sending input? | The participant explains each step and identifies the separate input action without coaching. |
| PhoneLab showed 29.4 fps for frames queued to render. | Which status does a person need during a session? | The normal view communicates connection state and control availability. Diagnostics label the metric and avoid presenting it as displayed FPS or latency. |
| The preview cleared after Stop, revoke, backgrounding and closing the dummy window. | Is the end of sharing clear on both devices? | The host shows why the session ended. The phone clears the stream and offers a next action without restoring control automatically. |

## Editable Figma draft

The draft contains five portrait iPhone frames and two Mac Companion panels. It starts at code comparison and covers view-only, host permission, phone opt-in, input, and the ended session. The board uses SF Pro and the iPhone status bar from the iOS and iPadOS 26 library. Device names and the matching code are fictional examples.

| Check | Result |
|---|---|
| Editable canvas | PASS. Review board contains 62 text layers and five instances of the status bar. |
| Visual review | PASS for the draft board. Checked the rendered frame labels, action alignment and text fit at board scale. |
| Clickable prototype | NOT TESTED. The current frames are static. |
| Brand and design system | Pending full brief. The draft uses provisional type, color and copy for the walkthrough. |

The working file is in the Figma draft space. Its review link is shared in the project conversation.

## Provider states supported by current evidence

| Provider | Observed in the feasibility test | How to represent the limitation |
|---|---|---|
| Codex | The official app-server reported an idle temporary thread in an isolated signed-out profile. | Show verified session status only when available. Live task output and approvals remain unverified. |
| Claude Code | Setup and SessionStart hooks ran in an isolated CLI profile. | Show observed events when available. An approval surface depends on verification of the provider's response interface. |
| Antigravity | The official CLI initialized ACP and required sign-in for the session list. | Keep sign-in required distinct from an empty list. Live task status and approvals remain unverified. |

For each provider, show unknown or unsupported when a capability cannot be verified. Keep authorized manual remote viewing as a fallback. Design samples should use fictional workspaces and sessions. [Provider evidence](../research/AGENT-FEASIBILITY.md)

## Inputs for the first visual pass

Review the Phase 04 brief for the required naming and brand options, design system coverage, device frames, prototype scope and Figma destination. The repository name is useful as a working reference while the product name remains open. The navigation and consent states above are stable enough to bring into the brief review.
