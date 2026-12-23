# Project Specification

## Product
**Aetherion Universe** is a cross-platform science-fiction open-world game combining exploration, life simulation, construction, economy, social organization and multiplayer.

## Platforms and rendering
- Initial targets: Windows PC and Android.
- Unreal Engine 5 is the proposed engine; the exact version and Android toolchain must be pinned after environment validation.
- Use scalable quality tiers and platform-specific rendering profiles.
- Do not assume desktop rendering features or performance are available on Android.
- Camera: first-person and third-person, switchable where gameplay permits.

## World simulation
- Separate universes/instances containing star systems, stars, planets, moons and space locations.
- Planetary biomes may include oceans, deserts, forests, mountains and alien environments.
- Exploration includes stations, asteroids, comets and other space phenomena.
- World events and player actions can leave persistent consequences within the saved universe.

## Characters and society
- Multiple humanoid and alien species.
- Character life stages, needs, health, food, water and rest.
- Skills, professions, personality, relationships, families and descendants.
- Housing, property, culture and social customs.

## AI and ecology
- NPC routines, memory, personality, work, trade and social behavior.
- AI-controlled military and support units.
- Terrestrial, aquatic, aerial and alien wildlife.
- Feeding, hunting, reproduction, growth, aging, migration and territorial behavior.
- Ecosystem changes caused by environmental events and player activity.

## Construction, technology and economy
- Homes, settlements, cities, bases, stations, factories, farms and guild structures.
- Spacecraft, fighters, transports, cargo ships, ground vehicles, robots and drones.
- Customization, upgrades, fuel, maintenance and repair.
- Player trade, businesses, jobs, wages, property, resource extraction, production, taxes and market simulation.

## Organizations, governance and conflict
- Guilds, alliances, governments, empires, territories, fleets and armies.
- Player organization leaders and political officeholders are real players.
- Governance may include laws, appointments, diplomacy, treaties, taxes, war and peace.
- Armies can combine real player characters with AI-controlled NPC units.
- Conflict may affect settlements, infrastructure, planets, routes, markets and ecosystems.
- Destruction and recovery must be represented as persistent world-state changes, not merely visual effects.

## Communication
- Text: private messages, groups, guild, alliance, planet, system, universe and war channels.
- Voice: private/group calls, proximity voice and organization/operation channels.
- Moderation: volume controls, mute, block, report and moderation tools.

## Multiplayer constraints
- Preferred model: player-hosted sessions, direct/P2P and LAN when feasible.
- No first-party dedicated game-server fleet is planned.
- Third-party relay, NAT traversal, authentication, matchmaking or voice services may still be required.
- Host migration and persistence require explicit consistency, security and recovery design.
- A player-hosted architecture has limits: no guaranteed 24/7 availability, host authority risks, bandwidth limits and finite session scale.

## Non-goals for the first playable milestone
- A galaxy-scale MMO.
- Unlimited simultaneous players.
- Fully simulated entire planets at all times.
- Guaranteed lossless host migration under every network failure.
- Equal ultra-quality graphics across PC and Android.

## First vertical slice
A small environment with one player character, movement, camera switching, interaction, a basic NPC, a simple creature and save/load. Multiplayer follows once the single-player simulation loop is measurable and stable.
