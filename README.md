# U7 In-Wall adapter for a 2-gang Gira Standard 55 frame

The adapter sits on the wall over the (empty) data box, right of a 2-gang frame. Screws run
backplate -> adapter -> left/right threaded holes of the box. Print one per access point.

## 1. Measure, then set these in `u7_adapter.scad`
All positions are from the centre of the data box (midway between its two screw holes).

| Parameter | Now | What to measure |
|---|---|---|
| `frame_offset` | 5 | How far the middle socket insert sticks out from the wall, minus 11.4, plus about 1 |
| `frame_edge_x` | -30.65 | Right edge of the fitted 2-gang frame (negative = left) |
| `insert_edge_x` | -43.5 | Right edge of the middle insert |
| `box_screw_spacing` | 60 | Distance between screw holes; confirm the thread is M3 |
| `opening` | 46 | Must clear the U7's rear RJ45 housing |
| `box_relief_d` / `_z` | 72 / 1 | Must clear any box rim that is proud of the wall |

Also confirm the backplate slots line up with the box holes (about 59.8 mm apart according to the
install guide drawing) and that the wall is flat over 78 x 116 mm.

## 2. Export
    openscad -D 'part="gauge"'   -o u7_gauge.stl   u7_adapter.scad
    openscad -D 'part="adapter"' -o u7_adapter.stl u7_adapter.scad

## 3. Print
- **Gauge first** (1.2 mm thick). Check screw holes, frame edge and cable opening on the wall.
- Adapter: U7 face down on the bed, so **flip the STL**. No supports. 4 walls, 30% infill or more.
- PETG or ASA, not PLA: the wall side of the U7 gets hot.

## 4. Install
1. Switch off the breaker and verify the sockets are dead before removing the frame.
2. Check that the data box is separated from the mains boxes (closed partition or sealed tunnel).
3. Fit the 2-gang frame and check that it fully covers and holds both mains inserts.
4. Use the gauge to mark the left screw on the frame's right edge. Remove the frame, then file a
   half-round notch about 2 mm deep and 4 mm wide. It is hidden behind the U7.
5. Refit the frame, feed the cable through, place adapter and backplate.
6. Use M3 machine screws. Length = plate thickness + adapter height (16.4) + depth from the wall
   to the thread + about 8 mm. Probably M3x35, but measure. The supplied wall screws and #6-32
   screws do not fit an M3 thread. Tighten the left screw lightly: it bears on the thin lip.
7. Connect the cable and hang the U7.

The U7 covers the right ~6 mm of the middle socket, so many plugs will not fit there.
