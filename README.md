# Cinema Ticket Booking — Interactive Seat Map

Mid-term project for **Mobile App Development**: Topic #2 — **Cinema Auditorium Seat Map** (Interactive Spatial Map).

## 1. Mô tả đề tài (Topic Description)
An interactive cinema auditorium seat map rendered on a single Flutter `CustomPainter` Canvas.
- **Scale & Layout**: 174 seats across 3 zones separated by a centre aisle and zone gaps:
  - **Standard** (Rows `A`–`G`, 12 seats/row = 84 seats, 80.000 đ)
  - **VIP** (Rows `H`–`M`, 12 seats/row = 72 seats, 120.000 đ)
  - **Couple** (Rows `N`–`P`, 6 double-wide seats/row = 18 seats, 220.000 đ)
- **Visual States (color + non-color cue)**:
  - **Available**: Zone-tinted fill + solid border (Couple seats are double-wide).
  - **Selected**: Warm amber fill + bright border + checkmark icon.
  - **Booked**: Muted dark grey fill + diagonal `X`.
  - **Locked**: Dark desaturated fill + circle-slash icon.
- **Interactions**: One-finger pan with viewport bounds, two-finger pinch-to-zoom around the focal point, accurate tap hit-testing after pan/zoom, collapsible Legend, multi-criteria Filter Bar with dimming and empty-result banner, animated Reset View, and an expandable `DraggableScrollableSheet` synced two-way with the Canvas.

## 2. Hướng dẫn chạy (How to Run)
- **Prerequisites**: Flutter stable SDK, Dart 3 (null-safety).
- **Install dependencies**:
  ```bash
  flutter pub get
  ```
- **Run**: Open the project in Android Studio and run on an Android emulator or device.
- **Analyze & Test**:
  ```bash
  flutter analyze
  flutter test
  ```

## 3. Kiến trúc mã nguồn (Source Code Architecture)
Feature-first separation of data, pure geometry/math, state, Canvas painting, and UI:
```text
lib/
  main.dart                  # ProviderScope + CinemaBookingApp
  models/
    seat.dart                # Seat, SeatType, SeatStatus
    filter_state.dart        # FilterState, StatusFilter
  data/
    mock_seat_data.dart      # Deterministic seeded Random(42) generator
  logic/
    seat_layout.dart         # Computes world-space Rect/RRect once
    view_transform.dart      # ViewTransform math + ViewController (ChangeNotifier)
    hit_tester.dart          # Pure world/screen point -> Seat? hit-testing
  state/
    providers.dart           # Riverpod providers (seats, layout, view, selection, filter)
  painting/
    cinema_colors.dart       # Centralized dark cinema color palette
    cinema_painter.dart      # Single-Canvas CustomPainter with cached resources
  ui/
    cinema_screen.dart       # Scaffold, AppBar (Reset View), FilterBar, Stack
    seat_map_view.dart       # GestureDetector (onScale* + onTapUp) + CustomPaint
    legend_panel.dart        # Collapsible Legend overlay
    filter_bar.dart          # Type/Status FilterChips + "no seats match" banner
    selection_sheet.dart     # DraggableScrollableSheet synced with Canvas
test/
  seat_layout_test.dart      # Seat count, determinism, no overlaps, couple width
  view_transform_test.dart   # Round-trip, focal zoom, clampOffset, rotation, focusOn
  hit_tester_test.dart       # Default/pan/zoom(0.5,1,3)/gap/couple/aisle + selection
  selection_sheet_test.dart  # Empty state, summary, tap-to-focus, remove sync
  filter_test.dart           # Type/status filter, 0-match, survival across filter/reset
  widget_test.dart           # Portrait & landscape rendering + selection persistence
```

## 4. Cách tổ chức dữ liệu (Data Organization)
- `Seat` has an immutable base `SeatStatus { available, booked, locked }`.
- **Selected is NOT a `SeatStatus`**: selection is stored separately in `SelectionNotifier` (`Set<String>` preserving insertion order, max 8 seats). Deselecting always restores the exact prior base status.
- `generateMockSeats({int seed = 42})` uses `Random(seed)` to deterministically generate 174 seats (~25% booked, ~4% locked, rest available).
- `SeatLayout.compute(seats)` calculates each seat's world-space `Rect`, `RRect`, `center`, `screenRect`, `zoneLabels`, `rowLabels`, and `worldBounds` once.

## 5. Công thức chuyển đổi tọa độ (Coordinate Transformation)
`ViewTransform` owns all 2D affine math:
- **World → Screen**: `screen = world * scale + offset`
- **Screen → World**: `world = (screen - offset) / scale`
- **Zoom about focal point**:
  1. On `onScaleStart`, record `startTransform` and `worldFocal = startTransform.toWorld(localFocalPoint)`.
  2. On `onScaleUpdate`, clamp `newScale = (startTransform.scale * details.scale).clamp(minScale, maxScale)`.
  3. Solve `worldFocal * newScale + newOffset = currentLocalFocal` → `newOffset = currentLocalFocal - worldFocal * newScale`.
- **Bounds clamping (`clampOffset`)**: Keeps at least `min(40% of viewport, 70% of scaled map size)` of `worldBounds` overlapping the viewport on each axis so the map retains a comfortable visible area near edges in both portrait and landscape.
- **Rotation**: On viewport size change, `ViewController.updateViewportSize` preserves the world point at the old viewport centre and re-clamps.

## 6. Phương pháp hit-testing (Hit-Testing)
`hitTestSeat({worldPoint, layout, scale})` is a pure function:
1. Convert tap `screenPoint` to `worldPoint = transform.toWorld(screenPoint)`.
2. **Exact hit pass**: If `geom.rect.contains(worldPoint)`, return `geom.seat` immediately (covers couple seats' second half).
3. **Edge-tolerance pass**: Inflate each seat `Rect` by `tolerance = min(max(seatGap / 2, (24.0 / scale - seatSize) / 2), aisleWidth / 2 - 2.0)` and pick the candidate with the smallest squared distance to `geom.center`. Capping below half the centre aisle ensures tapping the aisle returns `null`.

## 7. Quản lý trạng thái (State Management)
- Managed with `flutter_riverpod` (`seatsProvider`, `seatLayoutProvider`, `viewControllerProvider`, `selectedSeatIdsProvider`, `filterProvider`, `matchingSeatIdsProvider`).
- **Filtering rule**: Filtering only dims non-matching seats on the Canvas; it never mutates `selectedSeatIdsProvider`. Selected seats that do not match the active filter remain selected, stay in the bottom sheet, and keep their selection outline on the Canvas.
- **Reset View**: Smoothly animates (`Curves.easeInOutCubic`, 420ms) back to `fitToView` without clearing filters or selection.
- **Two-way sync**: Tapping a seat on the Canvas updates `SelectionSheet`; tapping an item in `SelectionSheet` calls `ViewController.focusOn` (animated) without changing selection; tapping remove updates the Canvas immediately.

## 8. Tối ưu hiệu năng (Performance Optimization)
- **Single Canvas**: All 174 seats, screen, aisle, and labels are drawn on one `CustomPainter`.
- **Zero widget rebuilds on pan/zoom**: `ViewController` (`ChangeNotifier`) is passed as `super(repaint: viewController)` to `CinemaPainter`, isolated inside a `RepaintBoundary`.
- **Zero allocations in `paint()`**: All `Paint`, `Path`, `TextPainter`, and `RRect` objects are pre-allocated once in `CinemaPainterCache` and `SeatLayout`.
- **Viewport culling**: Seats outside the visible world bounds are skipped before drawing.
- **Zoom-threshold labels**: Seat ID text is only drawn when `scale >= 0.75`.

## 9. Đường dẫn video minh họa (Demo Video)
- **Video Link**: [Watch Demo Video (Google Drive)](https://drive.google.com/file/d/1SwDRHjAZrWBrx-PMoSQj3_ZbAVb3tthH/view?usp=sharing) (demonstrating Pan, Pinch-to-Zoom, Tap selection/deselection, Filter Bar & "no seats match", Legend, Bottom Sheet expand/collapse/focus/remove, Reset View, and Portrait/Landscape rotation).

## 10. Nhật ký sử dụng AI Agent (AI Agent Usage Log)
- Detailed phase-by-phase log (including defects found and how they were fixed): [docs/AI_LOG.md](docs/AI_LOG.md).
- Architecture summary: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).
- Summary: AI Agent (Antigravity) was used across Phases 0–8 for project scaffolding, `SeatLayout` geometry, `ViewTransform` math, `hit_tester.dart`, `CinemaPainter`, Riverpod state, UI widgets, unit/widget tests, and documentation. Every phase was verified with `flutter analyze` and `flutter test` before committing.
