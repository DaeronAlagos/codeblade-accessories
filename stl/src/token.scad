// CodeBlade status token — parametric, double-sided.
//
// A 12 mm disc with a slight raised lip around each face and a status icon
// embossed (raised) in the middle of each face. Each token pairs two opposite
// statuses, one per face (e.g. FLOW / STUN).
//
// Icons are imported from pre-processed SVGs (strokes converted to filled
// paths; see ../build/svg/ produced by build.sh). Each icon is scaled by its
// bounding-box DIAGONAL so it always fits inside the lip regardless of aspect
// ratio (sizing by width alone let tall icons overflow into the lip, which
// produced coincident faces that CGAL dropped on STL export). The caller
// passes each icon's native width/height (viewBox units = mm):
//   openscad -o flow-stun.stl \
//     -D 'top_svg="../build/svg/flow.svg"' -D 'top_w=14.94' -D 'top_h=8.37' \
//     -D 'bottom_svg="../build/svg/stun.svg"' -D 'bottom_w=11.47' -D 'bottom_h=12.59' \
//     src/token.scad

/* [Dimensions] */
diameter     = 12;    // token diameter (mm)
total_th     = 2.0;   // overall token thickness, lip-tip to lip-tip (mm)
lip_w        = 0.7;   // radial width of the edge lip (mm)
lip_h        = 0.35;  // height the lip rises above each face (mm)
emboss_h     = 0.4;   // height the icon emboss rises above each face (mm)
icon_margin  = 0.4;   // clearance between icon and the inner edge of the lip (mm)
icon_grow    = 0.06;  // grow icon outline (mm): cleans self-intersections so
                      // CGAL keeps the emboss, and thickens the finest strokes

/* [Icons] */
// Paths are resolved relative to THIS file (src/), not the working directory.
top_svg    = "../build/svg/flow.svg";
top_w      = 14.937508;
top_h      = 8.3736773;
bottom_svg = "../build/svg/stun.svg";
bottom_w   = 11.47329;
bottom_h   = 12.589021;

/* [Quality] */
$fn = 64;

// ---- derived ----
r       = diameter / 2;
core_th = total_th - 2*emboss_h;            // core so emboss tips define total_th
eps     = 0.1;                              // fuse overlap so emboss/lip merge
                                            // volumetrically into the core (one solid)
avail_d = diameter - 2*lip_w - 2*icon_margin;  // diameter available to the icon

// Uniform scale so the icon's bounding-box diagonal == avail_d.
function fit_scale(w, h) = avail_d / sqrt(w*w + h*h);

// Raised geometry growing +Z from the face plane (z=0), fused eps into the core.
module raise(h) {
    translate([0, 0, -eps])
        linear_extrude(height = h + eps)
            children();
}

module lip_ring() {
    raise(lip_h)
        difference() {
            circle(r = r);
            circle(r = r - lip_w);
        }
}

module icon(svg, w, h, flip = false) {
    raise(emboss_h)
        mirror([flip ? 1 : 0, 0, 0])
            // offset() in token-space: Clipper re-polygonizes the messy import
            // into clean simple polygons (so CGAL keeps it) and grows the
            // finest strokes a touch for printability.
            offset(delta = icon_grow)
                scale(fit_scale(w, h))
                    import(svg, center = true);
}

module face(svg, w, h, flip = false) {
    lip_ring();
    icon(svg, w, h, flip = flip);
}

module token() {
    // core disc, centered on z = 0
    translate([0, 0, -core_th/2])
        linear_extrude(height = core_th)
            circle(r = r);

    // top face
    translate([0, 0, core_th/2])
        face(top_svg, top_w, top_h);

    // bottom face: mirror to -Z; icon mirrored in X so it reads correctly
    // when the token is flipped over.
    mirror([0, 0, 1])
        translate([0, 0, core_th/2])
            face(bottom_svg, bottom_w, bottom_h, flip = true);
}

token();
