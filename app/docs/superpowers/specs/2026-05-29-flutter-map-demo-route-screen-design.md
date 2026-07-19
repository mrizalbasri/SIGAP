# Flutter Map Demo in RouteScreen

Date: 2026-05-29
Owner: GitHub Copilot
Status: Draft

## Context

We need a fast, keyless map demo for the Route tab. The app already has RouteScreen with mock TPS checkpoints and UI. The demo should show a map with TPS markers and a polyline route, using dummy coordinates for now.

## Goals

- Show an OpenStreetMap-based map inside RouteScreen.
- Render markers for all TPS checkpoints.
- Render a polyline connecting checkpoints in order.
- Keep the rest of the RouteScreen UI intact (existing cards/metrics).
- Require no API key or billing.

## Non-Goals

- Real-time GPS tracking or live location.
- Turn-by-turn routing or traffic.
- Offline tiles.
- Web support beyond basic Flutter Web compatibility.

## Data Model

Create a small, local list of TPS points for demo purposes:

- name: string
- lat: double
- lng: double

The list order defines the route polyline. Later this can be replaced by real data.

## UI Placement

- The map occupies the main area at the top of RouteScreen.
- Existing RouteScreen panels (TPS list, metrics, and controls) remain below or as an overlay, depending on the current layout constraints.

## Map Behavior

- Tile source: OpenStreetMap tiles.
- Initial camera: fit bounds to all TPS points with padding.
- Markers: one marker per TPS, visually consistent with the app theme.
- Polyline: a single line connecting TPS points in order.
- Attribution: show OSM attribution widget to comply with usage requirements.

## Error and Empty States

- If the TPS list is empty, show a simple placeholder text over the map area: "Belum ada rute".
- If tiles fail to load, map area remains blank, but UI should not crash.

## Dependencies

- flutter_map
- latlong2

## Testing and Validation

- Run the app and verify the map loads.
- Verify markers appear for all TPS points.
- Verify the polyline connects markers in order.
- Verify the RouteScreen UI still renders correctly.
- Verify OSM attribution is visible.
