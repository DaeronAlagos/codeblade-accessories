// CodeBlade HONOUR token — hexagonal, single-sided.
//
// The honour token has a special shape (a ~30mm hexagon) to set it apart from
// the round status tokens. The honour icon is embossed on the top face only;
// the back is flat. Shares the lip/emboss/offset-clean approach of token.scad.
//
//   openscad -o honour.stl \
//     -D 'icon_svg="../build/svg/honour.svg"' -D 'icon_w=271.25214' -D 'icon_h=246.86264' \
//     src/honour.scad

/* [Dimensions] */
across_corners = 30;    // hex size, vertex to vertex (mm)
total_th       = 2.5;   // overall thickness, back face to emboss tip (mm)
lip_w          = 1.2;   // radial width of the edge lip (mm)
lip_h          = 0.5;   // height the lip rises above the top face (mm)
emboss_h       = 0.5;   // height the icon emboss rises above the top face (mm)
icon_margin    = 1.2;   // clearance between icon and the inner edge of the lip (mm)
icon_grow      = 0.06;  // grow icon outline (mm): cleans geometry for CGAL and
                        // thickens the finest strokes for printability

/* [Icon] */
// Path is resolved relative to THIS file (src/), not the working directory.
icon_svg = "../build/svg/honour.svg";
icon_w   = 271.25214;
icon_h   = 246.86264;

/* [Quality] */
$fn = 64;

// ---- derived ----
R          = across_corners / 2;            // hex circumradius
core_th    = total_th - emboss_h;           // back-to-top-face thickness
eps        = 0.1;                           // fuse overlap (emboss/lip into core)
clip_inset = lip_w + icon_margin;           // icon may fill to here, inside the lip
clip_pt    = R - clip_inset / cos(30);      // point-to-point half-width of that area

// Fill the icon's WIDTH out to the clip area (honour art is wider than tall);
// any overflow past the inner hexagon is trimmed by clip() for a framed look,
// so the emboss reaches right up to the lip without poking through the slants.
function fit_scale(w, h) = 2 * clip_pt / w;

module clip() {
    offset(delta = -clip_inset) hexagon(R);
}

module hexagon(rad) {
    circle(r = rad, $fn = 6);
}

// Raised geometry growing +Z from the top face (z=0), fused eps into the core.
module raise(h) {
    translate([0, 0, -eps])
        linear_extrude(height = h + eps)
            children();
}

module lip_ring() {
    raise(lip_h)
        difference() {
            hexagon(R);
            offset(delta = -lip_w) hexagon(R);
        }
}

module icon() {
    raise(emboss_h)
        intersection() {
            // Round-join offset (offset(r=...), not delta=...): re-polygonizes the
            // self-intersecting honour outline into a clean, closed region so CGAL
            // accepts it. delta=/miter joins spike to huge spurious geometry on
            // this icon's near-degenerate segments; round joins cannot.
            offset(r = icon_grow)
                scale(fit_scale(icon_w, icon_h))
                    import(icon_svg, center = true);
            clip();
        }
}

module honour_token() {
    // core hex, flat back; back face at -core_th, top face at 0
    translate([0, 0, -core_th])
        linear_extrude(height = core_th)
            hexagon(R);

    // top face only: lip + embossed honour icon
    lip_ring();
    icon();
}

honour_token();
