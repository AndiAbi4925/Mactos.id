# Mactos.id product requirements

Mactos.id is a native remote desktop app for securely viewing and controlling a Mac from an iPhone or iPad. The first release targets a private local network. A private remote path follows after it passes an independent security and connection review. The direction is local-first, open-source after license review, and free of any required subscription or product sign-in.

## MVP

| Area | Requirement | Acceptance |
|---|---|---|
| Device home | Discover available Macs, identify trusted devices by name, and distinguish available, offline, loading and error states. | The user can identify a Mac, connect or add one, and find a safe recovery action when discovery fails. |
| Pairing | Guide Mac Companion setup, camera and Local Network permissions, QR or code comparison, and owner approval. | A matching code and explicit host approval are required before sharing. Expiry and mismatch clear the pending request. |
| Device trust | Identify devices, show trusted devices, and give the owner a way to revoke access. | Revoked identities cannot reconnect. Persistent trust requires separate verification before release. |
| Remote display | Stream the Mac display with visible connection and view-only states. Handle orientation and display geometry changes, fit, zoom and accessible controls. | The Mac screen dominates portrait, landscape and iPad. Disconnection clears the preview. Frame rate and latency must be measured on supported devices. |
| Remote input | Support pointer, keyboard, and touch with trackpad as the default. Start each session in view-only. | Owner grants control and client explicitly enables input. Revocation and stale sessions block input, with release of held keys or buttons. |
| Host and recovery | Show outgoing sharing, incoming requests, trusted devices, permissions, active sessions and a visible Stop Sharing action. | Recovery shows a cause and action. Reconnect re-authenticates and starts view-only. No automatic restoration of control. |

Users access any permitted application through the Mac's ordinary desktop UI. Full desktop capture, system input, persistent trust and reconnection are planned. Phase 03 demonstrated one local dummy-window stream, QR and consent, dummy-counter input, and session shutdown. It left sustained 1080p30 and input-to-display p95 unverified. No promise of access to sleeping, offline, closed-lid or locked Macs.

## Out of scope

Agent Desk, provider integrations, agent monitoring and AI approval tools are removed from the product scope. Public control ports, mandatory sign-in, a paywall and production relay infrastructure are excluded. Retain ordinary user-initiated remote interaction with applications.

## Review and evidence

Use the [current design baseline](design/PHASE-04-BASELINE.md), [architecture](ARCHITECTURE.md), [security scope](SECURITY.md) and [PoC evidence](qa/POC-REPORT.md). The design gate requires owner selection of a visual direction before final identity, variables, reusable components and hi-fi prototyping. Phase 05 requires separate owner approval.
