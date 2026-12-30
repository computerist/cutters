// A dough stamp that matches the cutter made by Cutter.scad.
//
// The stamp is a thin plate in the shape of the "cutter" layer, shrunk slightly
// so it slides down inside the cutter. Whatever is drawn on the "stamp" layer
// stands up from its face and gets pressed into the dough. On the back is a
// grip to hold it by.
//
// Draw closed shapes on the "stamp" layer: OpenSCAD ignores open lines. With no
// "stamp" layer in the drawing you get a stamp with a plain face.
//
// The dough comes out as a mirror image of the drawing, because the cutter and
// stamp are both flipped over to use them, so draw any lettering backwards.
//
// Modelled the way up it should be printed: grip on the bed, design facing up,
// with supports under the plate so that any rough surface is on the back.

file        = "cutter.dxf"; // drawing holding both layers
clearance   = 0.5;          // gap between stamp and cutter, all the way round
plate       = 3;            // thickness of the stamp
relief      = 2;            // how far the design stands up, i.e. how deep it presses
grip_height = 20;           // how far the grip stands out from the back
grip_inset  = 7;            // the grip is the outline shrunk by this much, so it
                            // suits the shape; use more for a slimmer grip. If it's
                            // more than the shape has room for, there is no grip!
grip_flare  = 3;            // how far the grip widens where it joins the plate

module face() {
  offset(delta = -clearance)
    import (file = file, layer = "cutter");
}

// Shrinking by an extra 1 and growing back rounds off the corners.
module grip_shape(grow = 0) {
  offset(r = 1 + grow, $fn = 32)
    offset(delta = -(grip_inset + 1))
      import (file = file, layer = "cutter");
}

module grip() {
  step = 0.5;
  linear_extrude(height = grip_height + 0.01)
    grip_shape();
  // widens at 45 degrees, for strength
  for (i = [step : step : grip_flare])
    translate([0, 0, grip_height - grip_flare + i - step])
      linear_extrude(height = grip_flare - i + step + 0.01)
        intersection() {
          face();
          grip_shape(i);
        }
}

grip();

translate([0, 0, grip_height]) {
  linear_extrude(height = plate)
    face();

  // Trimmed to the face, so nothing sticks out and catches on the cutter.
  linear_extrude(height = plate + relief)
    intersection() {
      face();
      import (file = file, layer = "stamp");
    }
}
