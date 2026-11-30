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
| `key_x`, `key_y` | 27.4, 27.65 | Centres of the backplate's four outer diagonal slots |
| `key_slot_w`, `key_slot_l` | 4.4, 8.7 | Width and length of those slots |
| `key_h` | 1.2 | Must be less than the backplate thickness, so the keys cannot touch the U7 |
| `floor_w`, `floor_h` | 82, 119.6 | Flat part of the backplate's wall side |
| `bevel_h` | 5 | Height of the backplate's sloped edge (estimate) |
| `box_relief_d` / `_z` | 72 / 1 | Must clear any box rim that is proud of the wall |

Also confirm the backplate slots line up with the box holes (about 59.8 mm apart according to the
install guide drawing) and that the wall is flat over 78 x 116 mm.

## 2. Export
    openscad -D 'part="gauge"'   -o u7_gauge.stl   u7_adapter.scad
    openscad -D 'part="adapter"' -o u7_adapter.stl u7_adapter.scad

    openscad -D 'part="key_gauge"' -o u7_key_gauge.stl u7_adapter.scad

Four keys on the U7 side fit the backplate's outer diagonal slots and stop it sliding.
Set `keys = false` to leave them out. A sloped 3 mm rim also cradles the backplate's bevelled edge,
except on the left beside the socket; `cradle = false` removes it.

## 3. Print
- **Gauge first** (1.2 mm thick). Check screw holes, frame edge and cable opening on the wall.
- **Key gauge** (top slice with keys and rim): lay the backplate on it. It must lie flat without
  rocking (if not, raise `cradle_gap`), the keys must drop into the slots and the screw slots must line up. Adjust the key parameters if they do not.
- Adapter: **wall side down, keys up** (as exported). Enable supports: they are needed under the
  left lip and in the 1 mm relief around the box. 4 walls, 30% infill or more.
  With `keys = false` and `cradle = false` it can be flipped U7 face down and printed without supports.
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
   Check that the rim does not block the U7's release hole.
7. Connect the cable and hang the U7.

The U7 covers the right ~6 mm of the middle socket, so many plugs will not fit there.
