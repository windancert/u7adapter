# U7 In-Wall adapter for a 2-gang Gira Standard 55 frame

The adapter sits on the wall over the (empty) data box, right of a 2-gang frame. Screws run
backplate -> adapter -> left/right threaded holes of the box. If the frame is on the right of the
data box instead, rotate the adapter 180° (it is symmetric top to bottom, keys included); no mirroring
needed. The backplate keeps its own orientation, latch at the top. There are two variants:

| `variant` | For | Wall to backplate | STL |
|---|---|---|---|
| `wire` | bare UTP cable in the box | 16.4 | `u7_adapter.stl` |
| `socket` | UTP socket that stays, plus a short patch cable | 55 (`socket_height`) | `u7_adapter_socket.stl` |

Both are hollow: an outer shell, a ledge under the plate edge, and two full-height ribs that carry
the screw posts and keys. `hollow = false` gives the solid version.

## 1. Measure, then set these in `u7_adapter.scad`
All positions are from the centre of the data box (midway between its two screw holes).

| Parameter | Now | What to measure |
|---|---|---|
| `frame_offset` | 5 | Set to `insert_notch` + `frame_gap_z` (1.5) + 3.5: a closed left side that stays stiff |
| `frame_edge_x` | -30.65 | Right edge of the fitted 2-gang frame (negative = left) |
| `frame_r` | 0 | Corner radius of the frame end (datasheet: 4). 0 gives a square pocket there: hidden, and no risk of touching |
| `frame_side_h`, `frame_round_w` | 6, 12.1 | Frame's rounded front edge: straight side height, and how far in the rounding reaches (measured) |
| `insert_edge_x` | -43.5 | Right edge of the middle insert |
| `insert_notch` | 0 | Extra notch for the middle insert. 0 is fine if it sticks out less than about 1 mm past the frame (assumed, not measured) |
| `box_screw_spacing` | 60 | Distance between screw holes; confirm the thread is M3 |
| `opening` | 46 | Must clear the U7's rear RJ45 housing |
| `key_x`, `key_y` | 27.9, 27.8 | Centres of the four outer diagonal slots (checked: 74.5 mm between inner edges of opposite slots) |
| `key_slot_w`, `key_slot_l` | 4.5, 9.0 | Width and length of those slots (measured) |
| `key_h` | 1.8 | Must be less than the backplate thickness (2.3, measured) |
| `plate_w`, `plate_h` | 98.4, 136.3 | Backplate outside (measured) |
| `floor_w`, `floor_h` | 89.4, 127.8 | Flat part of the backplate's wall side (measured) |
| `bevel_h` | 5 | Height of the backplate's sloped edge (estimate) |
| `box_relief_d` / `_z` | 72 / 1 | Must clear any box rim that is proud of the wall |

Also confirm the backplate slots line up with the box holes (about 59.8 mm apart according to the
install guide drawing) and that the wall is flat over 78 x 116 mm.

Only for `variant = "socket"`:

| Parameter | Now | What to measure |
|---|---|---|
| `ring_size` | 71 | Metal support ring of the UTP socket |
| `ring_t` | 1.5 | Ring thickness at the screws; the posts rest on it |
| `ring_z` | 4 | Must clear anything on the ring outside the module |
| `rib_l_socket` | 5 | The module must fit between x = -25 and x = 25 and within y = +/-25 up to 14 mm high |

## 2. Export
    openscad -D 'part="gauge"'   -o u7_gauge.stl   u7_adapter.scad
    openscad -D 'part="adapter"' -o u7_adapter.stl u7_adapter.scad

    openscad -D 'variant="socket"' -o u7_adapter_socket.stl u7_adapter.scad
    openscad -D 'part="key_gauge"' -o u7_key_gauge.stl u7_adapter.scad

Four keys on the U7 side fit the backplate's outer diagonal slots and stop it sliding.
Set `keys = false` to leave them out. A sloped 2 mm rim also cradles the backplate's bevelled edge,
all the way round. The left side is closed above a pocket for the frame (and, in `wire`, a notch for
the socket insert if `insert_notch` > 0). With too little height over the insert it falls back to an open left side.
`cradle = false` removes it.

## 3. Print
- **Gauge first** (1.2 mm thick). Check screw holes, frame edge and cable opening on the wall.
- **Key gauge** (top slice with keys and rim): lay the backplate on it. It must lie flat without
  rocking (if not, raise `cradle_gap`), the keys must drop into the slots and the screw slots must line up. Adjust the key parameters if they do not.
- Adapter: **wall side down, keys up** (as exported). 4 walls. Supports:
  `wire`: under the closed left side (open to the left) and in the 1 mm relief. `socket`: under the
  ceiling of the frame pocket (open to the left) and under the ribs over the 4 mm ring pocket.
- PETG or ASA, not PLA: the wall side of the U7 gets hot.

## 4. Install
1. Switch off the breaker and verify the sockets are dead before removing the frame.
2. Check that the data box is separated from the mains boxes (closed partition or sealed tunnel).
3. Fit the 2-gang frame and check that it fully covers and holds both mains inserts.
4. Use the gauge to mark the left screw on the frame's right edge. Remove the frame, then file a
   half-round notch about 2 mm deep and 4 mm wide. It is hidden behind the U7.
5. Refit the frame, feed the cable through, place adapter and backplate.
6. Use M3 machine screws. Length = plate thickness + adapter height (16.4 or 55) + depth from the wall
   to the thread + about 8 mm. Probably M3x35 (`wire`) or M3x70-75
   (`socket`), but measure. The supplied wall screws and #6-32
   screws do not fit an M3 thread. Tighten the left screw lightly: it bears on the thin lip.
   Check that the rim does not block the U7's release hole.
   `socket`: remove the UTP cover plate, keep the module and ring. The box screws at left and right
   are replaced by the long M3 screws, which then also hold the ring.
7. Connect the cable and hang the U7.

The U7 covers the right ~6 mm of the middle socket, so many plugs will not fit there.

## References
- UniFi U7 In-Wall installation guide (backplate drawing, slot positions): https://dl.ui.com/qig/u7-iw/
- UniFi U7 In-Wall tech specs (dimensions): https://techspecs.ui.com/unifi/wifi/u7-iw
- UniFi U7 In-Wall box contents (backplate image): https://techspecs.ui.com/unifi/wifi/u7-iw#in-the-box
- Gira Standard 55 brochure, Dutch (frame dimensions): https://download4.gira.de/data3/Gira_Standard_55_NL.pdf
