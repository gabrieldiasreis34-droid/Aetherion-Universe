# Networking and Persistence Architecture

## Chosen direction
Hybrid player-hosted sessions:
- The active session is simulated by a player host.
- Peers connect directly where possible; LAN is supported where practical.
- External relay/NAT traversal services may be needed for networks that cannot establish direct connections.
- When all players leave, save the world and close the live session.
- When a player returns, load the latest valid checkpoint and create a new session host.

## Host migration flow
1. Detect host loss using heartbeat/time-out rules.
2. Freeze or restrict critical state-changing actions during transition.
3. Elect an eligible peer using deterministic criteria (connectivity, stability, hardware capacity and agreed policy).
4. Transfer the latest validated snapshot and event-log tail available to peers.
5. Establish the new authority and reconnect clients.
6. Validate inventory, ownership, economy and world-state invariants.
7. Resume; if migration fails, recover from the newest valid checkpoint.

## Consistency and anti-exploit safeguards
- Periodic snapshots and bounded event logs.
- Replicated or distributed recovery copies for critical state.
- Versioned save schema and integrity checks.
- Idempotent transaction identifiers for trades and inventory changes.
- Server-authoritative terminology must not be used to imply a dedicated server exists; authority is temporarily assigned to the host.
- Host authority is a trust limitation. Competitive economies and high-stakes PvP may require trusted external validation or a different architecture.

## Persistence lifecycle
- Active: host maintains authoritative session state.
- Migration: state-changing operations are paused or restricted.
- Dormant: all players left; persist checkpoint and close session.
- Resume: load checkpoint, validate schema and integrity, then start a new host session.

## Known limitations
- If the newest state exists only on the disconnected host, some recent progress may be lost.
- Migration can require a pause and may fail if no suitable peer remains.
- Player-hosted sessions do not provide guaranteed 24/7 simulation.
- Cross-universe coordination, large-scale battles and voice may require external coordination services.
- P2P does not eliminate infrastructure costs or network engineering.

## Prototype acceptance tests
- Host exits normally with two or more peers connected.
- Host process is force-closed.
- Candidate host disconnects during migration.
- Network partitions and high latency.
- Reconnect after dormant save.
- Inventory/trade replay does not duplicate items or currency.
- Save corruption falls back to a prior valid checkpoint.
