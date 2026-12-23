# Aetherion Universe

A cross-platform sci-fi open-world life simulation for **Windows PC and Android**, planned around Unreal Engine 5.

> **Project status:** foundation and technical specification. No playable build or APK exists yet.

## Vision
Explore persistent science-fiction worlds; live through character life stages; build settlements and organizations; interact with AI-driven characters and ecosystems; and play online through player-hosted hybrid sessions.

## Target platforms
- Windows PC
- Android

## Core pillars
- Exploration: planets, moons, solar systems, stations and space travel.
- Life simulation: character progression, needs, relationships, professions and families.
- Living worlds: AI-driven NPCs, wildlife, ecosystems and environmental consequences.
- Creation and economy: construction, production, trade, property and resources.
- Player governance: guilds, alliances, governments, diplomacy and wars led by real players.
- Combined forces: human players and AI-controlled units in the same armies.
- Communication: text channels and voice features with moderation controls.
- Multiplayer: player-hosted sessions with hybrid host migration and save/recovery.

## Networking direction
The current design avoids operating our own dedicated game servers. Sessions are player-hosted, with direct/P2P or LAN connectivity where practical. Online connectivity may still require third-party infrastructure for NAT traversal, relays, authentication, matchmaking or voice. This design is not equivalent to a 24/7 massive persistent MMO.

## Development approach
Build a small, testable vertical slice first, then expand:
1. Project foundation and platform profiles.
2. One small explorable environment, player character and basic interaction.
3. NPC and wildlife simulation.
4. Building and resource loop.
5. Player-hosted multiplayer, persistence and host migration.
6. Social systems, organizations and larger world simulation.

## Documentation
- [Project specification](docs/PROJECT_SPEC.md)
- [Networking architecture](docs/NETWORK_ARCHITECTURE.md)
- [Development roadmap](docs/ROADMAP.md)

## Important
Performance targets, supported devices and feature scope must be validated through prototypes and real-device testing. High-end visual features will require scalable settings and platform-specific trade-offs.
