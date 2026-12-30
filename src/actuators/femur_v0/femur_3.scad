// e-HobbyT — implantation réglable du fémur et du genou, V0.
// Repère local : X arrière, Y supérieur, Z transversal (axe du genou).
// Toutes les coordonnées : mm ; rotations OpenSCAD : degrés [X,Y,Z].
// Assemblage de référence et monobloc V0 imprimable platine en bas.
// Prototype de géométrie uniquement, essais à la main sous faible effort.
// V3 : dégagement des joues, profil effilé et raccordement continu aux longerons.
use <../triple_drum/triple_drum.scad>
use <../knee_v0/knee.scad>
use <../pulley_v0/pulley.scad>

/* [Pièce] */
piece = "thigh"; // [assembly,thigh]

/* [Animation et genou] */
flex_deg = 60; // [0:1:120]
hip_height = 350;
neutral_flex = 60;
drum_ratio = 9;
drum_spin_neutral = -160;
animate = false;

/* [Triple tambour] */
drum_center = [0,236,0];
// Trois positions d'axe : -1 basse, 0 principale, 1 haute.
// La position basse reste à valider sur toute la course du genou.
drum_mount = 0; // [-1,0,1]
drum_alt_dy = 30;
drum_rot = [0,0,0];
// ±1 : sens de parcours de la corde sur les deux tambours.
drum_route_dir = -1; // [-1,1]
wraps_nominal = 2;
// Correction entière indépendante si le choix voisin de deux tours
// à l'angle neutre conduit à trop de spires pour la course disponible.
wraps70_delta = 0; // [-1:1:1]
wraps50_delta = 0; // [-1:1:1]

/* [Topologie des palans] */
// Inversion de l'ordre des deux poulies sur chaque palan, sans changer
// le sens de parcours des tambours ni le rapport différentiel de 9:1.
reverse_ext_loop = true;
reverse_flex_loop = false;

/* [Poulies basses — positions à angle neutre] */
lower_ext_pos = [-48,120,5];
lower_flex_pos = [48,120,5];
lower_ext_rot = [0,20,0];
lower_flex_rot = [0,-20,0];

/* [Renvois supérieurs] */
upper_ext_pos = [-45,305,18];
upper_flex_pos = [45,305,18];
// Rotation autour de Y = azimut du plan de la gorge ; 90° = plan YZ.
upper_ext_rot = [0,-5,0];
upper_flex_rot = [0,5,0];
tension_ext = 0; // [-7:0.5:7]
tension_flex = 0; // [-7:0.5:7]
tension_common = 0; // [-7:0.5:7]

/* [Cuisse monobloc] */
rail_x = 0;
rail_start_y = 46;
rail_length = 304; // étendue de la grille ; le monobloc rejoint la platine
rail_width = 34;
rail_t = 8;
rail_clear = 68;
grid_first_y = 56;
grid_pitch = 20;
bridge_heights = []; // facultatif, traverses anciennes (supports possibles)
shell_t = 4;
front_depth = 84; // avancée de la face avant depuis rail_x
front_curve_center = 36;
front_extra_width = 10;
window_centers_y = [132,255];
window_width_z = 68;
window_height_y = 100;
tensioner_top_y = 350;
tensioner_plate_width = 170; // diamètre antéro-postérieur de l'ellipse
plate_transverse = 120;
plate_x = -12;
tensioner_plate_t = 8;
hip_pass_d = 44;
hip_pass_pos = [0,0]; // X,Z du passage hanche-cuisse
tensioner_hole_d = 6.5;
drum_axle_hole_d = 8.5;
grid_hole_d = 5.3;
// Ogives orientées vers le haut de l'impression retournée.
print_teardrops = true;

/* [Câbles — ajustements de contacts] */
// Ordre FIXE des indices : basse E, haute E, Ø70, basse F, haute F, Ø50.
contact_in_delta = [0,0,0,0,0,0];
contact_out_delta = [0,0,0,0,0,0];
cord_d_display = 2;
arc_step = 7; // [3:1:15]

/* [Affichage] */
show_frame = true;
show_knee = true;
show_knee_bridge = true;
show_drum = true;
show_pulleys = true;
show_hardware = true;
show_tensioners = true;
show_cables = true;
show_short_U = true;
show_axes = false;
show_hip_ref = true;
show_diagnostics = true;

/* [Hidden] */
$fn=72;
q=animate ? 120*$t : flex_deg;
active_drum_center=drum_center+[0,drum_mount*drum_alt_dy,0];
plate_top=tensioner_top_y+tensioner_plate_t;
rail_outer_z=rail_clear/2+rail_t;
front_outer_z=rail_outer_z+front_extra_width;
rail_back=rail_x+rail_width/2;
rail_front=rail_x-rail_width/2;
eps=.02;
kr=45;
pr=20;
drum_w=54.6;
hoist_pitch=2.5;
groove_turns=5;
stage70_root=-8.5;  // 15.2 + 3.6 - 54.6/2
stage50_root=11.2;  // 34.9 + 3.6 - 54.6/2
stage70_mid=stage70_root+groove_turns*hoist_pitch/2;
stage50_mid=stage50_root+groove_turns*hoist_pitch/2;
stage_lims=[[-27.3,-12.1,51.2],[-12.1,7.6,36.2],[7.6,27.3,26.2]];
names=["basse E","haute E","Ø70","basse F","haute F","Ø50"];
stage_for_node=[-1,-1,1,-1,-1,2];
// Permutation du parcours, sans changer les indices physiques des noeuds.
// Parcours de référence : 70 -> basse F -> haute F -> 50 -> basse E -> haute E -> 70.
route_order=concat(reverse_ext_loop?[1,0]:[0,1],[2],
                   reverse_flex_loop?[4,3]:[3,4],[5]);
function route_index(i)=search(i,route_order)[0];
function route_next(i)=route_order[(route_index(i)+1)%6];
function route_prev(i)=route_order[(route_index(i)+5)%6];
assert(piece=="assembly" || piece=="thigh");
assert(q>=0 && q<=120);
assert(drum_mount==-1 || drum_mount==0 || drum_mount==1);
assert(rail_start_y<tensioner_top_y);
assert(rail_length>0 && rail_start_y+rail_length<=tensioner_top_y+eps);
assert(front_depth>front_curve_center && front_curve_center>rail_width/2);
assert(shell_t>0 && shell_t<rail_t);
assert(window_height_y>=window_width_z*1.3,
       "Les losanges doivent être suffisamment hauts pour l'impression retournée.");
assert(window_width_z/2<front_outer_z-shell_t);
assert(drum_alt_dy>drum_axle_hole_d+3);
assert(hip_pass_d>0 && tensioner_plate_t>0);
assert(abs(drum_route_dir)==1);
assert(wraps_nominal>=1 && wraps_nominal==floor(wraps_nominal), "Nombre nominal de tours entiers.");
assert(wraps70_delta==floor(wraps70_delta) && wraps50_delta==floor(wraps50_delta));
assert(wraps_nominal+wraps70_delta>=1 && wraps_nominal+wraps50_delta>=1);
assert(arc_step>0);
assert(rail_clear>=drum_w);
assert(abs(rot([0,0,1],drum_rot)[2])>0.1, "Axe du tambour quasi parallèle aux longerons : supports à revoir.");
assert(len(contact_in_delta)==6 && len(contact_out_delta)==6);

function clamp(x,a,b)=min(max(x,a),b);
function mod360(a)=a-360*floor(a/360);
function wrap180(a)=mod360(a+180)-180;
function rx(v,a)=[v[0],v[1]*cos(a)-v[2]*sin(a),v[1]*sin(a)+v[2]*cos(a)];
function ry(v,a)=[v[0]*cos(a)+v[2]*sin(a),v[1],-v[0]*sin(a)+v[2]*cos(a)];
function rz(v,a)=[v[0]*cos(a)-v[1]*sin(a),v[0]*sin(a)+v[1]*cos(a),v[2]];
function rot(v,a)=rz(ry(rx(v,a[0]),a[1]),a[2]);
function invrot(v,a)=rx(ry(rz(v,-a[2]),-a[1]),-a[0]);
function unit(v)=norm(v)>1e-8 ? v/norm(v) : [0,0,0];
function localpolar(r,a,z=0)=[r*cos(a),r*sin(a),z];
function wpt(c,a,v)=c+rot(v,a);
function sumv(v,i=0)=i>=len(v)?0:v[i]+sumv(v,i+1);
function spin_at(angle)=drum_spin_neutral+drum_ratio*(angle-neutral_flex);

// Node = [centre, rotation, rayon, direction du parcours, main hélice].
// main=0 pour poulies ; +1 Ø70 et -1 Ø50 comme triple_drum V0.
// Les noeuds restent dans l'ordre des indices physiques, même si le
// parcours change. La direction est un parcours de dessin,
// pas l'indication de la vitesse instantanée.
function lower_p(angle,is_ext)=
    (is_ext?lower_ext_pos:lower_flex_pos)+[0,(is_ext?-1:1)*kr*(angle-neutral_flex)*PI/180,0];
function nodes_at(angle)=[
    [lower_p(angle,true),lower_ext_rot,pr,reverse_ext_loop?1:-1,0],
    [upper_ext_pos+[0,tension_ext+tension_common,0],upper_ext_rot,pr,reverse_ext_loop?1:-1,0],
    [wpt(active_drum_center,drum_rot,[0,0,stage70_mid]),drum_rot,35,drum_route_dir,1],
    [lower_p(angle,false),lower_flex_rot,pr,reverse_flex_loop?-1:1,0],
    [upper_flex_pos+[0,tension_flex+tension_common,0],upper_flex_rot,pr,reverse_flex_loop?-1:1,0],
    [wpt(active_drum_center,drum_rot,[0,0,stage50_mid]),drum_rot,25,drum_route_dir,-1]
];
function cp(n,a,z=0)=wpt(n[0],n[1],localpolar(n[2],a,z));
function tangent_angle(n,p,outgoing)=
    let(v=invrot(p-n[0],n[1]),d=norm([v[0],v[1]]),
        a=atan2(v[1],v[0]),b=acos(clamp(n[2]/max(d,0.001),0,1)))
    a+(outgoing?-1:1)*n[3]*b;
// Tangences projetées successivement sur les deux plans de gorge.
// Pour les axes gauches, c'est une estimation : les angles en sortie
// sont ensuite mesurés sur les vrais points 3D (avec déport hélicoïdal).
function solve_edge(a,b,k=10,bi=undef)=
    let(b0=is_undef(bi)?tangent_angle(b,a[0],false):bi,
        ao=tangent_angle(a,cp(b,b0),true),
        bn=tangent_angle(b,cp(a,ao),false))
    k<=0?[ao,bn]:solve_edge(a,b,k-1,bn);
function edges_of(ns)=[for(i=[0:5])solve_edge(ns[i],ns[route_next(i)])];
function angles_of(ns)=
    let(ed=edges_of(ns))
    [for(i=[0:5])[ed[route_prev(i)][1]+contact_in_delta[i],
                  ed[i][0]+contact_out_delta[i]]];
function span_of(n,a)=n[4]==0?
    n[3]*mod360(n[3]*(a[1]-a[0])):
    n[3]*(360*(wraps_nominal+(n[4]>0?wraps70_delta:wraps50_delta))+wrap180(n[3]*(a[1]-a[0])));
function spans_of(ns,as)=[for(i=[0:5])span_of(ns[i],as[i])];
ref_nodes=nodes_at(neutral_flex);
ref_angles=angles_of(ref_nodes);
ref_spans=spans_of(ref_nodes,ref_angles);
// L'enroulement choisi au neutre reste continu pendant la flexion,
// même lorsque les deux tangentes d'un tambour sont presque opposées.
// Ne pas réappliquer wrap180 à l'écart des contacts : à +/-180°,
// cela ajouterait ou supprimerait artificiellement un tour complet.
function continuous_span(i,n,a)=n[4]==0?span_of(n,a):
    ref_spans[i]+wrap180(a[1]-ref_angles[i][1])-wrap180(a[0]-ref_angles[i][0]);
// Le choix entier de la spire est fixé à l'angle neutre, puis
// conservé : pas de saut artificiel d'une gorge à la suivante.
function ref_start(i)=
    let(hand=ref_nodes[i][4],raw=(ref_angles[i][0]-drum_spin_neutral)/(360*hand),
        ds=ref_spans[i]/(360*hand))
    raw+round(groove_turns/2-ds/2-raw);
function start_of(i,a,angle)=
    ref_nodes[i][4]==0?0:
    ref_start(i)+(wrap180(a[0]-ref_angles[i][0])-
    (spin_at(angle)-drum_spin_neutral))/(360*ref_nodes[i][4]);
function route_at(angle)=
    let(ns=nodes_at(angle),as=angles_of(ns),sp=[for(i=[0:5])continuous_span(i,ns[i],as[i])],
        st=[for(i=[0:5])start_of(i,as[i],angle)])
    [ns,as,sp,st];
function route_pt(rt,i,t)=
    let(n=rt[0][i],a=rt[1][i][0]+rt[2][i]*t,hand=n[4],
        z=hand==0?0:(rt[3][i]+rt[2][i]*t/(360*hand)-groove_turns/2)*hoist_pitch)
    cp(n,a,z);
function arc_length(rt,i)=
    let(n=rt[0][i],l=n[2]*abs(rt[2][i])*PI/180,
        dz=n[4]==0?0:rt[2][i]/(360*n[4])*hoist_pitch)
    sqrt(l*l+dz*dz);
function line_length(rt,i)=norm(route_pt(rt,route_next(i),0)-route_pt(rt,i,1));
function path_length(rt)=sumv([for(i=[0:5])arc_length(rt,i)+line_length(rt,i)]);
function fleet_angle(n,v)=asin(clamp(abs(unit(v)*rot([0,0,1],n[1])),0,1));
function tangent_error(n,v,a)=
    let(w=invrot(v,n[1]),p=unit([w[0],w[1],0]),
        t=localpolar(1,a+n[3]*90))
    acos(clamp(p*t,-1,1));
function turns_used(rt,i)=[rt[3][i],rt[3][i]+rt[2][i]/(360*rt[0][i][4])];
function turn_ok(rt,i)=let(ts=turns_used(rt,i))min(ts)>=0 && max(ts)<=groove_turns;
function stage_hit(p,j)=
    let(v=invrot(p-active_drum_center,drum_rot),s=stage_lims[j])
    v[2]>s[0] && v[2]<s[1] && norm([v[0],v[1]])<s[2]+cord_d_display/2;
function foreign_hits(rt,i)=
    let(a=route_pt(rt,i,1),b=route_pt(rt,route_next(i),0),
        sa=stage_for_node[i],sb=stage_for_node[route_next(i)])
    [for(j=[0:2])if(j!=sa && j!=sb &&
      len([for(k=[1:49])if(stage_hit(a+(b-a)*k/50,j))1])>0)j];
function bridge_hit(p,y)=abs(p[0]-rail_x)<17+cord_d_display/2 &&
    abs(p[1]-y)<5+cord_d_display/2 && abs(p[2])<rail_clear/2+cord_d_display/2;
function bridge_hits(rt,i)=
    let(a=route_pt(rt,i,1),b=route_pt(rt,route_next(i),0))
    [for(y=bridge_heights)if(len([for(k=[1:49])if(bridge_hit(a+(b-a)*k/50,y))1])>0)y];
rt=route_at(q);
rt_neutral=route_at(neutral_flex);

module line3(a,b,d=cord_d_display){
    v=b-a; L=norm(v);
    if(L>1e-5) translate(a) rotate([0,acos(clamp(v[2]/L,-1,1)),atan2(v[1],v[0])])
        translate([0,0,-.015]) cylinder(d=d,h=L+.03,$fn=12);
}
module ball3(p,d=cord_d_display){translate(p)sphere(d=d,$fn=12);}
module ring3(d1,d2,h){
    difference(){cylinder(d=d1,h=h,$fn=72);translate([0,0,-eps])cylinder(d=d2,h=h+2*eps,$fn=72);}
}
module rod3(a,b,d=8){line3(a,b,d);}
function loop_color(i)=i==0||i==1?[.08,.60,.36]:i==3||i==4?[.84,.39,.09]:[.42,.25,.75];
// Les deux brins reliant un palan aux tambours gardent sa couleur.
function edge_color(i)=loop_color(stage_for_node[i]<0?i:route_next(i));
module continuous_cable(rt){
    for(i=[0:5]){
        span=rt[2][i]; N=max(1,ceil(abs(span)/arc_step));
        bad=rt[0][i][4]!=0 && !turn_ok(rt,i);
        color(bad?[.95,.05,.08]:loop_color(i))
            for(k=[0:N-1]){
                a=route_pt(rt,i,k/N);b=route_pt(rt,i,(k+1)/N);
                line3(a,b);ball3(a);
            }
        color(len(foreign_hits(rt,i))+len(bridge_hits(rt,i))>0?[.95,.05,.08]:edge_color(i))
            line3(route_pt(rt,i,1),route_pt(rt,route_next(i),0));
    }
}

// Réutilisation des pièces existantes sans changer leurs cotes.
module femur_knee(){
    for(z=[-34,26])color([.25,.48,.7])translate([0,0,z])fork_cheek();
    if(show_knee_bridge)color([.35,.48,.62])translate([0,86,-26])fork_bridge();
    rotate([0,0,q]){
        color([.83,.58,.23])knee_pulley_centered();
        for(z=[-24,18])color([.30,.57,.70])translate([0,0,z])tibia_link();
        if(show_hardware){
            for(z=[-17.8,-10.8,3.8,10.8])color("silver")translate([0,0,z])ring3(22,8,7);
            color("silver")rotate([0,0,-150])translate([34,0,-19])cylinder(d=8,h=38);
            color("silver")rotate([0,0,-150])translate([34,0,-7])ring3(12,8.1,14);
        }
    }
    if(show_hardware)color("silver")translate([0,0,-42])cylinder(d=8,h=84);
}
module femur_drum(){
    translate(active_drum_center) rotate(drum_rot){
        rotate([0,0,spin_at(q)])translate([0,0,-drum_w/2])
            color([.70,.57,.29])triple_drum();
        if(show_hardware){
            color("silver"){
                translate([0,0,-rail_clear/2-rail_t-4])cylinder(d=8,h=rail_clear+2*rail_t+8);
                for(z=[-27.2,20.2])translate([0,0,z])ring3(22,8,7);
                translate([0,0,-rail_clear/2])ring3(11.5,8.1,rail_clear/2-27.2);
                translate([0,0,27.2])ring3(11.5,8.1,rail_clear/2-27.2);
            }
        }
    }
}
function clevis_anchor(n,upper)=wpt(n[0],n[1],[0,upper?32:-32,0]);
module femur_guide(n,upper){
    translate(n[0])rotate(n[1])rotate([0,0,upper?180:0]){
        color([.86,.64,.29])pulley_centered();
        for(z=[-13.5,7.5])color([.26,.49,.69])translate([0,0,z])cheek();
        if(show_hardware)color("silver"){
            translate([0,0,-3.5])ring3(22,8,7);
            for(z=[-7.5,3.5])translate([0,0,z])ring3(11.5,8.1,4);
            for(y=[0,-32])translate([0,y,-16.5])cylinder(d=8,h=33);
            translate([0,-32,-7.5])ring3(12,8.1,15);
        }
    }
    if(show_axes)color([.85,.1,.1])rod3(cp(n,0)-rot([n[2],0,28],n[1]),cp(n,0)-rot([n[2],0,-28],n[1]),1);
}

// Le câble court U est distinct du câble continu des palans.
// Ses extrémités suivent les axes d'attache des chapes basses.
function tc_knee(p,entry)=
    let(a=atan2(p[1],p[0]),b=acos(clamp(kr/max(norm([p[0],p[1]]),.001),0,1)))
    a+(entry?1:-1)*b;
function near(a,ref)=ref+wrap180(a-ref);
function U_length(rt,angle)=
    let(e=clevis_anchor(rt[0][0],false),f=clevis_anchor(rt[0][3],false),
        al=near(tc_knee(e,true),-180),ar=near(tc_knee(f,false),0),
        a=-150+angle,g=asin(15/kr),rpin=6+cord_d_display/2,
        a1=max(0,a-g-al),a2=max(0,ar-a-g),
        b=norm(localpolar(kr,g)-[34,rpin,0]))
    norm(e-localpolar(kr,al))+norm(f-localpolar(kr,ar))+
    kr*(a1+a2)*PI/180+2*b+PI*rpin;
module circ3(c,r,a,b,d=cord_d_display){
    N=max(1,ceil(abs(b-a)/arc_step));
    for(k=[0:N-1]){
        p=c+localpolar(r,a+(b-a)*k/N); pp=c+localpolar(r,a+(b-a)*(k+1)/N);
        line3(p,pp,d);ball3(p,d);
    }
}
module short_U(rt){
    e=clevis_anchor(rt[0][0],false);f=clevis_anchor(rt[0][3],false);
    al=near(tc_knee(e,true),-180); ar=near(tc_knee(f,false),0);
    a=-150+q;g=asin(15/kr); rpin=6+cord_d_display/2;
    color([.10,.66,.82]){
        line3(e,localpolar(kr,al));
        line3(localpolar(kr,ar),f);
        if(al<a-g)circ3([0,0,0],kr,al,a-g);
        if(ar>a+g)circ3([0,0,0],kr,a+g,ar);
        rotate([0,0,a]){
            line3(localpolar(kr,-g),[34,-rpin,0]);
            line3(localpolar(kr,g),[34,rpin,0]);
            circ3([34,0,0],rpin,90,270);
        }
    }
    if(show_diagnostics && (al>=a-g || ar<=a+g))
        echo("ALERTE U : poche d'ancrage en dehors de la zone de contact",al,ar);
}

// Monobloc imprimé tête en bas. Repère d'assemblage X (arrière),
// Y (haut), Z (transversal). Section en U ouverte vers l'arrière (+X).
// La partie rectiligne est affleurante avec les longerons et les
// interfaces de la fourche existante. Devant, demi-ellipse arrondie.
function perimeter_xz()=concat(

//    [rail_front,-rail_outer_z],
//    [[rail_back,-rail_outer_z],[rail_front,-rail_outer_z]],

  [
 //   [rail_front,0.1*rail_outer_z],

    for(a=[-90:3:90])
        [rail_x-front_curve_center +16 -(front_depth-front_curve_center)*cos(a) *1.6,
         front_outer_z*sin(a) * 1.1]

//    ,[rail_front,-0.1*rail_outer_z]
]    
    );
    
module outside_U_2d(){ polygon(perimeter_xz()); }

module shell_U_2d(){
    difference(){
        outside_U_2d();
        offset(delta=-shell_t) outside_U_2d();
        // Ouverture arrière : les deux longerons restent intacts.
        translate([rail_back-2*shell_t - 40,-rail_clear/2])
            square([5*shell_t+eps,rail_clear]);
    }
}
module xz_extrude(ymin,ymax,scaling=1){
    translate([0,ymax,0])rotate([90,0,0])
        linear_extrude(height=ymax-ymin,convexity=8, scale=scaling)children();
}
module elliptical_plate(){
    xz_extrude(tensioner_top_y,plate_top)
        translate([plate_x,0])
            scale([tensioner_plate_width/2,plate_transverse/2])
                circle(r=1,$fn=144);
}
// Coupe XY du trou traversant Z. Le sommet -Y devient le toit de
// l'ouverture après retournement à l'impression ; cercle conservé.
module axle_hole(d,h){
    r=d/2;
    linear_extrude(height=h,center=true,convexity=3)
        union(){
            circle(d=d,$fn=64);
            if(print_teardrops)
                polygon([[-r/sqrt(2),-r/sqrt(2)],
                         [0,-r*sqrt(2)],[r/sqrt(2),-r/sqrt(2)]]);
        }
}
module diamond_window(yc){
    // Extrusion le long de X ; profil dans le plan transversal Z/Y.
    // Ne traverse que la face avant, pas les longerons.
    translate([rail_x-front_depth-10,yc,0])rotate([0,90,0])
        linear_extrude(height=front_depth-front_curve_center+2,convexity=4)
            polygon([[0,-window_height_y/2],
                     [window_width_z/2,0],[0,window_height_y/2],
                     [-window_width_z/2,0]]);
}
module frame_blanks(){
    union(){
        xz_extrude(rail_start_y,tensioner_top_y+eps, scaling=[0.70,0.65]) shell_U_2d();
        for(z0=[-rail_outer_z,rail_clear/2])
            translate([rail_front-8,rail_start_y,z0])
                cube([rail_width+8,tensioner_top_y+eps-rail_start_y,rail_t]);
        elliptical_plate();
        // Anciennes traverses facultatives, aucune par défaut.
        for(y=bridge_heights)
            translate([rail_x-17,y-5,-rail_clear/2-eps])
                cube([34,10,rail_clear+2*eps]);
    }
}
module frame(){
    difference(){
        frame_blanks();
        // Dégagement constant entre les longerons, sans toucher à la platine.
        translate([rail_front-8-eps,rail_start_y-eps,-rail_clear/2])
            cube([rail_width+8+2*eps,tensioner_top_y-rail_start_y+eps,rail_clear]);
        for(yc=window_centers_y)diamond_window(yc);
        // Grille M5 : conserve notamment les quatre trous de chaque
        // joue de genou (Y=56,76,96 en recouvrement).
        for(x=[rail_x-10,rail_x+10],
            y=[grid_first_y:grid_pitch:rail_start_y+rail_length-5])
            translate([x,y,0])axle_hole(grid_hole_d,2*front_outer_z+4);
        // Les trois positions d'axe sont percées, indépendamment du choix drum_mount.
        for(dy=[-drum_alt_dy, 0,drum_alt_dy])
            translate(drum_center+[0,dy,0])rotate(drum_rot)
                axle_hole(drum_axle_hole_d,4*front_outer_z+8);
        // Passage central hanche-cuisse et deux passages M6 des
        // tensionneurs. Les coordonnées X/Z suivent leurs réglages.
        xz_extrude(tensioner_top_y-eps,plate_top+eps){
            translate(hip_pass_pos)circle(d=hip_pass_d,$fn=96);
            for(p=[upper_ext_pos,upper_flex_pos]) {
                translate([p[0],p[2]])circle(d=tensioner_hole_d,$fn=64);
                translate([p[0]-15,p[2]])circle(d=tensioner_hole_d,$fn=64);
                translate([p[0]+15,p[2]])circle(d=tensioner_hole_d,$fn=64);
            }
        };
        xz_extrude(tensioner_top_y-eps,plate_top+eps){
          translate( [0, 50] ) circle(d=tensioner_hole_d,$fn=64);
          translate( [0, -50] ) circle(d=tensioner_hole_d,$fn=64);
          translate( [50, 0] ) circle(d=tensioner_hole_d,$fn=64);
          translate( [-50, 0] ) circle(d=tensioner_hole_d,$fn=64);

          translate( [50/sqrt(2.0), 50/sqrt(2.0)] ) circle(d=tensioner_hole_d,$fn=64);
          translate( [-50/sqrt(2.0), 50/sqrt(2.0)] ) circle(d=tensioner_hole_d,$fn=64);
          translate( [50/sqrt(2.0), -50/sqrt(2.0)] ) circle(d=tensioner_hole_d,$fn=64);
          translate( [-50/sqrt(2.0), -50/sqrt(2.0)] ) circle(d=tensioner_hole_d,$fn=64);
        }
    }
}
module thigh_print(){
    // Platine supérieure sur le plateau Z=0, longueur vers +Z.
    translate([0,0,plate_top])rotate([-90,0,0])frame();
}
module tensioner_envelope(n){
    p=clevis_anchor(n,true);
    // Vis de traction et support sur la traverse haute, modèle de volume.
    top=[p[0],tensioner_top_y+tensioner_plate_t+4,p[2]];
    color([.67,.67,.68])rod3(p,top,6);
    color([.53,.61,.70,.70])translate([p[0]-9,p[1]-5,p[2]-11])cube([18,10,22]);
    color("silver")translate(top)rotate([90,0,0])cylinder(d=11,h=5,$fn=6);
}
if(piece=="thigh")thigh_print();
else {
    if(show_frame)color([.52,.62,.72,.72])frame();
    if(show_knee)femur_knee();
    if(show_drum)femur_drum();
    if(show_pulleys)for(i=[0,1,3,4])femur_guide(rt[0][i],i==1||i==4);
    if(show_tensioners)for(i=[1,4])tensioner_envelope(rt[0][i]);
    if(show_cables)continuous_cable(rt);
    if(show_short_U)short_U(rt);
    if(show_hip_ref)color([.42,.46,.54,.35])translate([0,hip_height,-rail_clear/2-rail_t-5])cylinder(d=8,h=rail_clear+2*rail_t+10);
    if(show_axes){
        color("red")rod3([0,0,0],[90,0,0],1.2);
        color("green")rod3([0,0,0],[0,380,0],1.2);
        color("blue")rod3([0,0,0],[0,0,65],1.2);
    }
    if(show_diagnostics){
        echo("topologie",reverse_ext_loop,reverse_flex_loop,
             "parcours ferme", [for(i=route_order)names[i]]);
        echo("flexion",q,"rotation tambour",spin_at(q),"rapport ideal",drum_ratio);
        echo("axe tambour actif",active_drum_center,"position",drum_mount);
        echo("longueur boucle geometrique (mm)",path_length(rt),
             "variation depuis neutre (mm)",path_length(rt)-path_length(rt_neutral));
        echo("longueur U geometrique (mm)",U_length(rt,q),
             "variation U depuis neutre (mm)",U_length(rt,q)-U_length(rt_neutral,neutral_flex));
        for(i=route_order){
            j=route_next(i);
            v=route_pt(rt,j,0)-route_pt(rt,i,1);
            echo("brin",names[i],names[j],"L mm",norm(v),
                 "angles latéraux aux deux bouts (deg)",fleet_angle(rt[0][i],v),fleet_angle(rt[0][j],v),
                 "écarts tangents projetés (deg)",tangent_error(rt[0][i],v,rt[1][i][0]+rt[2][i]),
                 tangent_error(rt[0][j],v,rt[1][j][0]));
            if(len(foreign_hits(rt,i))>0)
                echo("ALERTE enveloppe autre étage tambour (0=100;1=70;2=50)",names[i],names[j],foreign_hits(rt,i));
            if(len(bridge_hits(rt,i))>0)echo("ALERTE passage dans traverse",names[i],names[j],bridge_hits(rt,i));
        }
        for(i=[2,5]){
            echo(names[i],"spires entree/sortie",turns_used(rt,i),"plage 0..5",turn_ok(rt,i));
            if(!turn_ok(rt,i))echo("ALERTE enroulement hors gorge",names[i]);
        }
        for(i=[1,4])if(clevis_anchor(rt[0][i],true)[1]+9>=tensioner_top_y)
            echo("ALERTE chape haute trop proche de la platine",names[i]);
    }
}
