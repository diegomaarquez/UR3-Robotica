---
layout: default
title: Ejecución y validación
description: Configuración de Simulink, conexión con RoboDK, interfaces MATLAB y resolución de problemas del sistema UR12e.
permalink: /documentacion/
---
<section class="page-hero">
  <p class="eyebrow"><span class="status-dot"></span> 03 / EJECUCIÓN Y VALIDACIÓN</p>
  <h1>Integración,<br><span class="highlight">pruebas y fallos.</span></h1>
  <p>Procedimiento para preparar la estación, ejecutar el modelo temporal y diagnosticar los problemas encontrados durante la integración.</p>
</section>

<section class="section article-section">
  <div class="section-kicker"><span>CONFIGURACIÓN</span><span class="kicker-line"></span><span>SIMULINK · CONTROL_UR12e</span></div>
  <div class="prose wide-prose">
    <p>La configuración del archivo <code>Control_UR12e.slx</code> establece una simulación de 0 a 74 s, solver <code>ode4</code> y paso fijo de 0.09 s.</p>
  </div>
  <div class="data-table-wrap"><table class="data-table">
    <thead><tr><th>Parámetro</th><th>Valor documentado</th><th>Uso</th></tr></thead>
    <tbody>
      <tr><td>Modelo</td><td><code>Control_UR12e.slx</code></td><td>Planificador, cinemática, pinza e interfaz.</td></tr>
      <tr><td>Tipo de paso</td><td>Fixed-step</td><td>Avance temporal determinista.</td></tr>
      <tr><td>Solver</td><td><code>ode4</code></td><td>Runge–Kutta de cuarto orden.</td></tr>
      <tr><td>Fixed-step size</td><td>0.09 s</td><td>Paso fijado en la configuración del .slx.</td></tr>
      <tr><td>Stop time</td><td>74 s</td><td>Duración total del ciclo barista.</td></tr>
    </tbody>
  </table></div>
</section>

<section class="section article-section">
  <div class="section-kicker"><span>PROTOCOLO DE EJECUCIÓN</span><span class="kicker-line"></span><span>PREPARACIÓN DE LA ESTACIÓN</span></div>
  <div class="equation-steps">
    <article><span>01</span><div><h3>Abrir RoboDK</h3><p>Cargar la estación con el UR12e, el mecanismo <code>RobotiQ 2F-140 Gripper (Mechanism)</code>, <code>Referencia_Cafetera</code>, <code>Referencia_Vaso</code> y <code>Posicionar vaso</code>.</p></div></article>
    <article><span>02</span><div><h3>Verificar nombres e ítems</h3><p>Comprobar la jerarquía y los nombres exactos que consultan los scripts. Los objetos manipulables deben quedar bajo sus marcos de referencia, no directamente bajo la raíz de la estación.</p></div></article>
    <article><span>03</span><div><h3>Limpiar referencias persistentes</h3><p>Al modificar o volver a cargar la estación, ejecutar <code>clear all</code> en MATLAB para descartar las referencias persistentes de Robolink, robot, pinza y objetos.</p></div></article>
    <article><span>04</span><div><h3>Ejecutar y verificar</h3><p>Usar la configuración del modelo: <code>ode4</code>, paso fijo de 0.09 s y Stop time de 74 s. Revisar las señales articulares, cartesianas y de error en los Scopes y Displays.</p></div></article>
  </div>
</section>

<section class="section article-section">
  <div class="section-kicker"><span>INTERFAZ MATLAB</span><span class="kicker-line"></span><span>SIMULINK ↔ ROBODK</span></div>
  <div class="report-section-content standalone-content">
    <h2>Funciones de conexión y control</h2>
    <p class="prose">El bloque <code>Control_Gripper</code> llama a <code>RoboDK_gripper</code> en cada paso. Los estados de agarre son niveles mantenidos durante sus intervalos, no pulsos únicos: 1 entre 10.5–38 s, 2 entre 38–39 s, 3 entre 50.5–64.5 s y 4 entre 64.5–65.5 s.</p>
    <div class="method-table">
      <details class="source-detail"><summary><code>RoboDK_getRobot_UR12e.m</code> · conexión persistente</summary><pre class="code-snippet"><code>function robot_item = RoboDK_getRobot_UR12e()
persistent RDK
persistent robot
if isempty(robot)
    RDK = Robolink();
    RDK.setRunMode(1);
    robot = RDK.Item('UR12e');
    if robot.Valid() == 0
        error('No robot selected or available');
    end
    fprintf('Robot selected: %s\n', robot.Name());
end
robot_item = robot;
end</code></pre></details>
      <details class="source-detail"><summary><code>RoboDK_Joints_UR12e.m</code> · lectura articular</summary><pre class="code-snippet"><code>function q_robot = RoboDK_Joints_UR12e()
robot = RoboDK_getRobot_UR12e();
q_robot = robot.Joints();
end</code></pre><p>La API devuelve el estado articular actual del robot en grados.</p></details>
      <details class="source-detail"><summary><code>RoboDK_moveRobot_UR12e.m</code> · envío de articulaciones</summary><pre class="code-snippet"><code>function RoboDK_moveRobot_UR12e(q)
robot = RoboDK_getRobot_UR12e();
robot.setJoints(q);
end</code></pre><p>El chart <code>Mover_UR12e</code> convierte de radianes a grados antes de llamar a esta función; el puente no convierte ni usa <code>MoveJ</code>.</p></details>
      <details class="source-detail"><summary><code>RoboDK_gripper.m</code> · apertura y sujeción</summary><pre class="code-snippet"><code>function RoboDK_gripper(apertura_mm, estado_agarre)
persistent RDK gripper cafetera ref_cafetera vaso ref_vaso ref_entrega

if isempty(RDK) || ~gripper.Valid() || ~vaso.Valid()
    RDK          = Robolink;
    gripper      = RDK.Item('RobotiQ 2F-140 Gripper (Mechanism)');
    cafetera     = RDK.Item('cafetera', RDK.ITEM_TYPE_OBJECT);
    ref_cafetera = RDK.Item('Referencia_Cafetera');
    vaso         = RDK.Item('vaso', RDK.ITEM_TYPE_OBJECT);
    ref_vaso     = RDK.Item('Referencia_Vaso');
    ref_entrega  = RDK.Item('Posicionar vaso');
end

gripper.setJoints(apertura_mm);
if estado_agarre == 1
    cafetera.setParentStatic(gripper);
elseif estado_agarre == 2
    cafetera.setParentStatic(ref_cafetera);
elseif estado_agarre == 3
    vaso.setParentStatic(gripper);
elseif estado_agarre == 4
    if ref_entrega.Valid()
        vaso.setParentStatic(ref_entrega);
    else
        vaso.setParentStatic(ref_vaso);
    end
end
end</code></pre><div class="state-key"><span>0 sin evento</span><span>1 agarrar cafetera</span><span>2 liberar cafetera</span><span>3 agarrar vaso</span><span>4 liberar vaso</span></div></details>
    </div>
  </div>
</section>

<section class="section article-section">
  <div class="section-kicker"><span>MODELO AUXILIAR</span><span class="kicker-line"></span><span>JACOBIANO SIMBÓLICO</span></div>
  <div class="prose wide-prose">
    <p><code>Jacobiano.m</code> construye las transformaciones DH del UR12e con el TCP, deriva simbólicamente las coordenadas de posición y genera <code>jacobiano_UR12e.m</code> (requiere Symbolic Math Toolbox). El resultado es un Jacobiano de posición de 3 × 6, no un Jacobiano espacial completo. Ambos archivos se conservan como herramienta auxiliar; el modelo <code>Control_UR12e.slx</code> ejecuta la cinemática inversa analítica de <code>cin_inv</code> y no invoca este Jacobiano.</p>
    <p><a class="underlined-link" href="https://github.com/diegomaarquez/UR3-Robotica/tree/main/Matlab">Consultar scripts MATLAB del proyecto <span aria-hidden="true">↗</span></a></p>
  </div>
</section>

<section class="section article-section">
  <div class="section-kicker"><span>DIAGNÓSTICO</span><span class="kicker-line"></span><span>FALLOS Y SOLUCIONES</span></div>
  <div class="data-table-wrap"><table class="data-table">
    <thead><tr><th>Síntoma</th><th>Causa</th><th>Medida aplicada</th></tr></thead>
    <tbody>
      <tr><td>Objeto no se acopla a la pinza</td><td>El mecanismo RobotiQ se trata como mecanismo articulado, no como herramienta para <code>AttachClosest</code>.</td><td>El código usa <code>setParentStatic</code> para los objetos y <code>setJoints</code> para los dedos.</td></tr>
      <tr><td>Salto articular durante la rutina</td><td>Singularidad de muñeca <code>S₅ ≈ 0</code> o cambio de rama de <code>atan2</code>.</td><td>Separar rotaciones y traslaciones, interpolar transiciones con quinticas y ajustar <code>q₃</code>, <code>q₄</code> y <code>q₆</code>.</td></tr>
      <tr><td>Auto-colisión al salir de Home</td><td>La transición directa a la primera solución puede plegar el brazo contra la base.</td><td>cin_inv divide la transición: Home → <code>q_paso</code> (0–2.5 s), y después <code>q_paso</code> → solución calculada (2.5–5 s).</td></tr>
      <tr><td>Objetos desplazados tras detener una simulación</td><td>Se interrumpió el ciclo antes de los eventos de liberación.</td><td>No existe reinicio automático en el código actual; reubicar objetos en RoboDK y limpiar referencias persistentes antes de repetir.</td></tr>
    </tbody>
  </table></div>
</section>

<section class="section article-section">
  <div class="section-kicker"><span>ARTEFACTOS DEL MODELO</span><span class="kicker-line"></span><span>REPRODUCIBILIDAD</span></div>
  <div class="article-grid">
    <h2>Modelo y<br><span class="serif-italic">verificación.</span></h2>
    <div class="prose">
      <p>El proyecto incluye el modelo <code>Control_UR12e.slx</code> y los archivos MATLAB de conexión y control. La imagen interactiva de la portada usa la vista previa incrustada en ese modelo; los puntos seleccionables abren los bloques de función y muestran su propósito, señales y fragmentos del código contenido en el chart.</p>
      <p>El archivo de caché <code>Control_UR12e.slxc</code> se excluye por ser regenerable. El <code>.slx</code> es la fuente de verdad para el cableado, parámetros internos y código completo de Stateflow/MATLAB Function.</p>
      <a class="underlined-link" href="https://github.com/diegomaarquez/UR3-Robotica/blob/main/Matlab/Control_UR12e.slx?raw=true">Descargar modelo Control_UR12e.slx <span aria-hidden="true">↗</span></a>
      <a class="underlined-link" href="{{ '/' | relative_url }}#arquitectura">Volver al diagrama interactivo <span aria-hidden="true">↗</span></a>
    </div>
  </div>
</section>
<section class="page-next"><a href="{{ '/proyecto/' | relative_url }}"><span>SECCIÓN ANTERIOR · 01</span><strong>Descripción del sistema <span aria-hidden="true">↗</span></strong></a></section>
