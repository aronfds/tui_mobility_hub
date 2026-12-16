# TUI Mobility Hub - Flutter Trip Planner

This Flutter app loads the supplied flight data, finds up to five route
options, highlights the cheapest option, shows the selected route's legs and
total price, and plots that route on a map.

## Run the API

Extract the supplied challenge archive and run the standard-library API
server from its `api` directory:

```bash
python simple_server.py
```

The API listens on `http://127.0.0.1:8000` by default.

## Run the app

```bash
flutter pub get
flutter run
```

Platform URLs:

- iOS simulator: `http://127.0.0.1:8000`
- Android emulator: `http://10.0.2.2:8000`
- physical device: `http://<computer-LAN-IP>:8000`

The app defaults to `10.0.2.2:8000` on Android and `127.0.0.1:8000` elsewhere.
Override it with `--dart-define=API_BASE_URL=...` when using a different API
host.

## Architecture

- **Data:** HTTP-backed data source, JSON parsing models, and repository
  implementations.
- **Domain:** immutable entities, repository contracts, use cases, and the
  route-finding algorithm.
- **Presentation:** a Bloc manages loading, API results, city selections, and
  route-search state; smaller widgets render the selectors, route options, and
  map.
- **Core:** shared network client, API configuration, errors, logging, and
  GetIt dependency registration.

The layers live under `features/trip_planner/{data,domain,presentation}/` and
shared services live under `core/`.

Injectable generates the GetIt registration graph. The app uses `http` behind
the `NetworkClient` interface, Bloc for state management, and plain immutable
Dart classes for models and entities. Route calculation stays in the domain
layer, independent of Flutter and the API client.

## Screenshots

<details>
<summary>City selection and no-route states</summary>

| Selection screen | Departure picker |
|---|---|
| <img src="screenshots/Screenshot_1797416220.png" alt="Cape Town and London selected" width="240"> | <img src="screenshots/Screenshot_1797416233.png" alt="Departure city picker open" width="240"> |

| Destination picker | No route found |
|---|---|
| <img src="screenshots/Screenshot_1797416239.png" alt="Destination city picker open" width="240"> | <img src="screenshots/Screenshot_1797416314.png" alt="No route found for Porto to Sydney" width="240"> |

</details>

<details>
<summary>Route options, breakdowns, and map</summary>

| Route selection | Single-route result |
|---|---|
| <img src="screenshots/Screenshot_1797416327.png" alt="Sydney and Tokyo selected before route search" width="240"> | <img src="screenshots/Screenshot_1797416264.png" alt="Cape Town to London route result" width="240"> |

| Route map | Cheapest route with an alternative |
|---|---|
| <img src="screenshots/Screenshot_1797416267.png" alt="Cape Town to London route displayed on the map" width="240"> | <img src="screenshots/Screenshot_1797416281.png" alt="Los Angeles to London route options" width="240"> |

| Alternative route selected | Multi-leg route breakdown |
|---|---|
| <img src="screenshots/Screenshot_1797416287.png" alt="Alternative Los Angeles to London route selected" width="240"> | <img src="screenshots/Screenshot_1797416300.png" alt="Los Angeles to New York options and route map" width="240"> |

| Sydney to Tokyo route options | Five-leg alternative selected |
|---|---|
| <img src="screenshots/Screenshot_1797416333.png" alt="Sydney to Tokyo route options and map" width="240"> | <img src="screenshots/Screenshot_1797416338.png" alt="Five-leg Sydney to Tokyo alternative selected" width="240"> |

</details>

## Route algorithm

The flight network is a directed, weighted graph: cities are vertices and
connections are directed edges. The route finder builds an adjacency list and
uses depth-first search (DFS) to enumerate simple routes (routes that do not
visit a city more than once). It sorts the candidates by total fare and returns
the five cheapest. The first is selected by default and marked “Best deal.”
Selecting another option updates the route details and map.

Let `V` be the number of cities, `E` the number of connections, and `P` the
number of simple routes found:

- Building the adjacency list takes `O(V + E)` time and space.
- DFS work is proportional to the partial paths it explores. The number of
  simple paths can grow exponentially and, in dense graphs, factorially with
  the number of cities.
- Storing all candidate routes takes up to `O(P * V)` space. Sorting uses
  `O(P log P)` comparisons; each comparison currently calculates route totals
  by walking the route, up to `O(V)` work.

**Trade-off:** the five-route limit applies after DFS has enumerated and sorted
all candidates. It limits the UI result count, but not worst-case search time
or memory use. This is acceptable for the supplied challenge dataset, but not
for an unbounded production network. With more time, replace exhaustive
enumeration with a K-shortest loopless paths algorithm such as Yen's algorithm,
and consider caching each candidate's total fare.

Connections are never reversed. Negative fares, unknown cities, missing
selections, same-city selections, and disconnected cities are handled
explicitly. A same-city selection produces no route options.

## Dependencies

- **http:** HTTP implementation behind the core `NetworkClient` interface.
- **flutter_bloc + bloc:** presentation state management with testable events
  and states.
- **get_it + injectable:** dependency registration and generated setup.
- **flutter_map + latlong2:** OpenStreetMap-based map rendering with route
  polylines and camera fitting.
- **flutter_svg:** native SVG loading for the API-provided city illustrations.
- **mocktail (dev dependency):** mocks the network client in data-source tests
  without generated mock files.

## Tests

Run from the project root:

```bash
flutter analyze
flutter test
```

The unit tests cover direct and indirect routes, sorted route options, the
five-route cap, cycles, duplicate and zero-price connections, disconnected and
same-city searches, and invalid route inputs. Parsing tests cover nested
connection coordinates, numeric prices, relative city image URLs, and
malformed data. The remote data source test uses Mocktail to stub and verify
network requests. The current widget test is a basic app-shell smoke test;
screen-level route selection and map interactions could use additional widget
tests.

Latest local verification: `flutter analyze` and `flutter test` both pass.

## Submission checklist

- Submit the complete project repository (or a ZIP of it), including `lib/`,
  `test/`, `pubspec.yaml`, and `pubspec.lock`.
- The API is supplied separately by the challenge and is not included or
  modified in this project. The app uses the platform defaults listed above;
  document any custom `API_BASE_URL` override if one is used.
- Run the analysis and test commands above before submitting.
- This README documents the architecture, key technical decisions, route
  algorithm, complexity, trade-offs, tests, and possible next improvements.
