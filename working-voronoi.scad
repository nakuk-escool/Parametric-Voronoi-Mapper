$fn = 30;

my_points = [[20, 20], [30, -20], [14, 60], [-55, 40], [60, -50], [17, 88], [57, 22], [-77, -67]];

function get_midpoint(p1, p2) = (p1 + p2) / 2;
function get_angle(p1, p2)    = let(delta = p2 - p1) atan2(delta[1], delta[0]);

//draw the initial unclipped perpendicular line
module draw_infinite_border(p1, p2, thickness, length=1000) {
    midpoint = get_midpoint(p1, p2);
    angle    = get_angle(p1, p2);
    
    translate(midpoint)
    rotate([0, 0, angle + 90])
    translate([-length/2, -thickness/2, 0])
    cube([length, thickness, 1]);
}

//remove 'pk' > 'p1' things
module cut_halfspace_towards(p1, pk) {
    midpoint = get_midpoint(p1, pk);
    angle    = get_angle(p1, pk);
    
    translate(midpoint)
    rotate([0, 0, angle])
    translate([0, -500, -5]) 
    cube([1000, 1000, 10]);  //trimmer block
}

//combine the line and clips
module draw_clean_voronoi_edge(p1, p2, all_points, thickness) {
    difference() {
        //bounadry
        draw_infinite_border(p1, p2, thickness);
        
        //'pk' trim loop
        for (pk = all_points) {
            if (pk != p1 && pk != p2) {
                cut_halfspace_towards(p1, pk);
            }
        }
    }
}

module graph_perfect_voronoi(points, line_thickness = 1.5) {
    //seed render
    for (p = points) {
        translate([p[0], p[1], 0]) 
        cylinder(h = 2, r = 2, center = true);
    }
    
    //draw border
    point_count = len(points);
    if (point_count > 1) {
        for (i = [0 : point_count - 2]) {
            for (j = [i + 1 : point_count - 1]) {
                draw_clean_voronoi_edge(points[i], points[j], points, line_thickness);
            }
        }
    }
}

graph_perfect_voronoi(my_points);
