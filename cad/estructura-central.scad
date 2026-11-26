// ====================================================================
// SISTEMA MODULAR EN 5 PIEZAS: NÚCLEO CUADRADO + 4 BRAZOS LM10UU
// ====================================================================

$fn = 64;

// --- SELECCIONA QUÉ PIEZA GENERAR ---
// 1 = Núcleo Central (56x56 mm, imprime 1 unidad)
// 2 = Brazo Lado LISO - Arriba-Izq (271mm)
// 3 = Brazo Lado LISO - Abajo-Izq (271mm)
// 4 = Brazo Lado MARCA - Arriba-Der (276mm)
// 5 = Brazo Lado MARCA - Abajo-Der (276mm)
// 6 = Casquillo reductor opcional (LM10UU 10mm -> varilla M8)
pieza = 6;

// --- 1. MEDIDAS REALES ENTRE VARILLAS (mm) ---
diametro_varilla = 8.0;
luz_corta        = 170.0; // Lados cortos
luz_larga_lisa   = 271.0; // Lado largo SIN marca
luz_larga_marca  = 276.0; // Lado largo CON marca

dist_x       = luz_corta + diametro_varilla;       // 178 mm
dist_y_lisa  = luz_larga_lisa + diametro_varilla;  // 279 mm
dist_y_marca = luz_larga_marca + diametro_varilla; // 284 mm

// --- 2. MEDIDAS PUNZÓN Y TUERCA T8 ---
lado_punzon      = 45.0;
rebaje_taco      = 2.5;   // Encaje inferior para el taco 45x45mm
cajeado_brida_sq = 24.0;  // Hueco cuadrado para tuerca latón
brida_t8_h       = 3.8;
cuello_t8        = 11.5;
patron_tornillos = 26.0;  // Cuadrado 26x26mm

// --- 3. DIMENSIONES DEL ENSAMBLAJE MODULAR ---
lado_nucleo      = 56.0;  // Base exterior cuadrada (56x56 mm)
altura_nucleo    = 13.0;  // Altura total del núcleo central
prof_encaje_braz = 4.5;   // Profundidad donde encaja cada brazo en el núcleo
ancho_lengueta   = 15.0;  // Ancho de la lengüeta de encaje del brazo
holgura_encaje   = 0.25;  // Tolerancia para que entre sin limar

// --- 4. MEDIDAS LM10UU ---
lm10_od       = 19.2;
lm10_h        = 29.0;
pared_soporte = 3.5;

// Ejecución según selección
if (pieza == 1) nucleo_central();
if (pieza == 2) brazo_esquina([-dist_x/2,  dist_y_lisa/2]);
if (pieza == 3) brazo_esquina([-dist_x/2, -dist_y_lisa/2]);
if (pieza == 4) brazo_esquina([ dist_x/2,  dist_y_marca/2]);
if (pieza == 5) brazo_esquina([ dist_x/2, -dist_y_marca/2]);
if (pieza == 6) casquillo_m8();

// --------------------------------------------------------------------
// 1. NÚCLEO CENTRAL CUADRADO
// --------------------------------------------------------------------
module nucleo_central() {
    difference() {
        union() {
            // Bloque cuadrado principal (56x56x13 mm)
            translate([0, 0, altura_nucleo/2])
                cube([lado_nucleo, lado_nucleo, altura_nucleo], center = true);
                
            // Flecha en relieve apuntando al lado de la MARCA (X positivo = 276 mm)
            translate([lado_nucleo/2 - 5, 0, altura_nucleo])
                cylinder(h = 1.5, r = 4, $fn = 3);
        }
        
        // Encaje inferior cuadrado para el taco de madera (45.4x45.4 mm)
        translate([0, 0, rebaje_taco/2 - 0.01])
            cube([lado_punzon + 0.4, lado_punzon + 0.4, rebaje_taco], center = true);
            
        // Cajeado cuadrado para la brida de la tuerca de latón
        translate([0, 0, rebaje_taco + brida_t8_h/2 - 0.01])
            cube([cajeado_brida_sq, cajeado_brida_sq, brida_t8_h], center = true);
            
        // Agujero pasante central para el cuello T8
        translate([0, 0, -1])
            cylinder(h = altura_nucleo + 2, d = cuello_t8);
            
        // 4 Cajeados superiores en las esquinas para encajar los 4 brazos
        esquinas_test = [
            [-dist_x/2,  dist_y_lisa/2],
            [-dist_x/2, -dist_y_lisa/2],
            [ dist_x/2,  dist_y_marca/2],
            [ dist_x/2, -dist_y_marca/2]
        ];
        
        for (pos = esquinas_test) {
            ang = atan2(pos[1], pos[0]);
            rotate([0, 0, ang])
                translate([25, 0, altura_nucleo - prof_encaje_braz/2 + 0.01])
                cube([32, ancho_lengueta + holgura_encaje, prof_encaje_braz], center = true);
        }
        
        // 4 Taladros pasantes (Ø3.5mm) que atraviesan núcleo y brazos hacia el taco
        for (x = [-patron_tornillos/2, patron_tornillos/2]) {
            for (y = [-patron_tornillos/2, patron_tornillos/2]) {
                translate([x, y, -1])
                    cylinder(h = altura_nucleo + 2, d = 3.5);
            }
        }
    }
}

// --------------------------------------------------------------------
// 2. BRAZO INDIVIDUAL CON LENGÜETA DE ENCAJE Y TORRE LM10UU
// --------------------------------------------------------------------
module brazo_esquina(pos) {
    ang = atan2(pos[1], pos[0]);
    dist_centro = norm(pos);
    grosor_brazo = 8.0;
    
    // Se genera centrado en origen y tumbado sobre X para imprimir fácil
    difference() {
        union() {
            // Lengüeta rebajada que encaja dentro del núcleo central (desde r=13 hasta r=28)
            translate([20.5, 0, prof_encaje_braz/2])
                cube([15.5, ancho_lengueta - holgura_encaje, prof_encaje_braz], center = true);
                
            // Cuerpo principal del brazo hasta la torre del LM10UU
            hull() {
                translate([28, 0, 0])
                    cylinder(h = grosor_brazo, d = ancho_lengueta + 3);
                translate([dist_centro, 0, 0])
                    cylinder(h = grosor_brazo, d = lm10_od + 2*pared_soporte);
            }
            
            // Torre cilíndrica vertical para el LM10UU (29 mm de alto)
            translate([dist_centro, 0, 0])
                cylinder(h = lm10_h, d = lm10_od + 2*pared_soporte);
        }
        
        // Alojamiento para el LM10UU + ranura de presión
        translate([dist_centro, 0, -1]) {
            cylinder(h = lm10_h + 2, d = lm10_od);
            translate([lm10_od/2, 0, (lm10_h+2)/2])
                cube([15, 1.8, lm10_h + 4], center = true);
        }
        
        // Taladro pasante Ø3.5mm en la lengüeta coincidiendo con el tornillo del núcleo
        // (La distancia radial al tornillo de esquina es sqrt(13^2 + 13^2) = 18.38 mm)
        translate([sqrt(pow(patron_tornillos/2, 2) + pow(patron_tornillos/2, 2)), 0, -1])
            cylinder(h = grosor_brazo + 2, d = 3.5);
    }
}

module casquillo_m8() {
    difference() {
        cylinder(h = lm10_h, d = 9.95);
        translate([0, 0, -1])
            cylinder(h = lm10_h + 2, d = 8.4);
        translate([4, 0, lm10_h/2])
            cube([6, 1.0, lm10_h + 2], center = true);
    }
}