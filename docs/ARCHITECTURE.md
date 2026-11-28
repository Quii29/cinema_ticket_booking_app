# Architecture Summary — Cinema Ticket Booking Seat Map

## 1. Layered Structure & Dependency Direction

The codebase follows a strict feature-first, unidirectional layered architecture:

```text
models/  ──▶  data/  ──▶  logic/  ──▶  painting/  ──▶  state/  ──▶  ui/
```

```mermaid
flowchart LR
  M["models/\nSeat, FilterState"] --> D["data/\ngenerateMockSeats"]
  M --> L["logic/\nSeatLayout, ViewTransform,\nViewController, hitTestSeat"]
  D --> S["state/\nRiverpod Providers"]
  L --> P["painting/\nCinemaPainterCache,\nCinemaPainter, CinemaColors"]
  L --> S
  P --> S
  S --> UI["ui/\nCinemaScreen, SeatMapView,\nFilterBar, LegendPanel,\nSelectionSheet / SidePanel"]
  P --> UI
```

## 2. Key Objects & Responsibilities

| Layer | File | Key Objects | Responsibility |
| --- | --- | --- | --- |
| **Models** | [seat.dart](../lib/models/seat.dart) | `Seat`, `SeatType`, `SeatStatus` | Immutable seat entity with base status `{available, booked, locked}` and VND pricing (`80k`, `120k`, `220k`). Selection is intentionally **not** a `SeatStatus`. |
| **Models** | [filter_state.dart](../lib/models/filter_state.dart) | `FilterState`, `StatusFilter` | Immutable filter criteria (`types`, `statuses`) and `matches(seat, selectedIds)` predicate. |
| **Data** | [mock_seat_data.dart](../lib/data/mock_seat_data.dart) | `generateMockSeats` | Deterministic `Random(42)` generator producing 174 seats (Standard `A`–`G` × 12, VIP `H`–`M` × 12, Couple `N`–`P` × 6). |
| **Logic** | [seat_layout.dart](../lib/logic/seat_layout.dart) | `SeatLayout`, `SeatGeometry`, `RowLabelLayout`, `ZoneLabelLayout` | Computes world-space `Rect`, `RRect`, `center`, `screenRect`, `zoneLabels`, `rowLabels`, and `worldBounds` once. |
| **Logic** | [view_transform.dart](../lib/logic/view_transform.dart) | `ViewTransform`, `ViewController` | Pure 2D affine math (`toScreen`, `toWorld`, `fitToView`, `clampOffset`, `zoomAroundFocal`) and `ChangeNotifier` camera controller (`focusOn`, `resetView`, rotation center preservation). |
| **Logic** | [hit_tester.dart](../lib/logic/hit_tester.dart) | `hitTestSeat`, `hitTestScreenPoint` | Pure hit-testing: exact `Rect` pass first (covers couple seats), then scale-aware edge-tolerance pass capped below half the centre aisle. |
| **Painting** | [cinema_colors.dart](../lib/painting/cinema_colors.dart) | `CinemaColors` | Centralized dark cinema color palette shared by Canvas and UI. |
| **Painting** | [cinema_painter.dart](../lib/painting/cinema_painter.dart) | `CinemaPainterCache`, `CinemaPainter` | Pre-allocates all `Paint`, `Path`, and laid-out `TextPainter` objects; draws the entire auditorium on a single Canvas with `repaint: viewController` and viewport culling. |
| **State** | [providers.dart](../lib/state/providers.dart) | `seatsProvider`, `seatLayoutProvider`, `cinemaPainterCacheProvider`, `viewControllerProvider`, `selectedSeatIdsProvider`, `filterProvider`, `matchingSeatIdsProvider` | Single source of truth surviving screen rotation. |
| **UI** | [cinema_screen.dart](../lib/ui/cinema_screen.dart) | `CinemaScreen` | Responsive portrait/landscape scaffold with AppBar (`Reset View`), `FilterBar`, `LegendPanel`, `SeatMapView`, and `SelectionSheet` / `SelectionSidePanel`. |
| **UI** | [seat_map_view.dart](../lib/ui/seat_map_view.dart) | `SeatMapView` | `GestureDetector` (`onScale*` + `onTapUp`) + `Listener` (mouse-wheel zoom) + `RepaintBoundary` + `ClipRect` + `CustomPaint`. |
| **UI** | [selection_sheet.dart](../lib/ui/selection_sheet.dart) | `SelectionSheet`, `SelectionSidePanel` | Portrait `DraggableScrollableSheet` and landscape collapsible side panel with two-way Canvas sync, tap-to-focus, and top-to-bottom expandable item details. |

## 3. How They Interact

1. **Pan & Pinch-to-Zoom**: `SeatMapView` captures `onScaleStart`/`Update`/`End` and delegates to `ViewController.applyScaleGesture`. `ViewController` updates its `ViewTransform` and calls `notifyListeners()`, which triggers `CinemaPainter.paint()` directly via `super(repaint: viewController)` **without rebuilding any Flutter widgets**.
2. **Tap Hit-Testing & Selection**: `SeatMapView.onTapUp` calls `hitTestScreenPoint`, which converts the tap to world coordinates via `ViewTransform.toWorld` and finds the target `Seat`. `SelectionNotifier.toggle(seat)` updates `selectedSeatIdsProvider` (max 8 seats; booked/locked rejected), updating both `CinemaPainter` and `SelectionSheet` / `SelectionSidePanel`.
3. **Filtering & Dimming**: `FilterBar` updates `filterProvider`. `matchingSeatIdsProvider` computes matching IDs without touching `selectedSeatIdsProvider`. `CinemaPainter` dims non-matching seats while keeping selection outlines visible.
4. **Two-Way Sync & Smooth Focus**: Tapping a ticket in `SelectionSheet` / `SelectionSidePanel` calls `ViewController.focusOn(geom.rect, seatId: seat.id)`, which smoothly interpolates the world-space focus point and scale (`420ms`, `Curves.easeInOutCubic`). Tapping `×` removes the seat from `selectedSeatIdsProvider` and updates the Canvas immediately.
5. **Rotation & Reset View**: On orientation change, `ViewController.updateViewportSize` preserves the world point at the viewport centre and re-clamps. `Reset View` smoothly animates back to `fitToView` without clearing filters or selection.
