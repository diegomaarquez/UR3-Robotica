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
    <p>La rutina tiene duración de 74 s y se describe con paso fijo de 0.02 s. La documentación de la implementación menciona tanto el modo <em>discrete (no continuous states)</em> como <em>ode3</em>; son elecciones distintas de solver en Simulink, por lo que hay que confirmar cuál quedó seleccionado en el archivo del modelo antes de reproducir la simulación.</p>
  </div>
  <div class="data-table-wrap"><table class="data-table">
    <thead><tr><th>Parámetro</th><th>Valor documentado</th><th>Uso</th></tr></thead>
    <tbody>
      <tr><td>Modelo</td><td><code>Control_UR12e.slx</code></td><td>Planificador, cinemática, pinza e interfaz.</td></tr>
      <tr><td>Tipo de paso</td><td>Fixed-step</td><td>Avance temporal determinista.</td></tr>
      <tr><td>Solver indicado</td><td>Discrete / ode3</td><td>Confirmar la selección exacta en Model Settings.</td></tr>
      <tr><td>Fixed-step size</td><td>0.02 s</td><td>Período de actualización documentado.</td></tr>
      <tr><td>Stop time</td><td>74 s</td><td>Duración total del ciclo barista.</td></tr>
    </tbody>
  </table></div>
</section>

<section class="section article-section">
  <div class="section-kicker"><span>PROTOCOLO DE EJECUCIÓN</span><span class="kicker-line"></span><span>PREPARACIÓN DE LA ESTACIÓN</span></div>
  <div class="equation-steps">
    <article><span>01</span><div><h3>Abrir RoboDK</h3><p>Cargar la estación con el UR12e, el mecanismo <code>RobotiQ 2F-140 Gripper (Mechanism)</code>, <code>Referencia_Cafetera</code>, <code>Referencia_Vaso</code> y <code>Posicionar vaso</code>.</p></div></article>
    <article><span>02</span><div><h3>Verificar nombres e ítems</h3><p>Comprobar la jerarquía y los nombres exactos que consultan los scripts. Los objetos manipulables deben quedar bajo sus marcos de referencia, no directamente bajo la raíz de la estación.</p></div></article>
    <article><span>03</span><div><h3>Reiniciar estado persistente</h3><p>Si se reinicia o modifica la estación, ejecutar <code>clear all</code> en MATLAB para descartar referencias persistentes antiguas de Robolink, robot, pinza y poses iniciales.</p></div></article>
    <article><span>04</span><div><h3>Configurar y simular</h3><p>Confirmar el solver, paso fijo de 0.02 s y Stop time de 74 s. Ejecutar el modelo con RoboDK disponible y verificar las señales articulares y cartesianas en los Scopes.</p></div></article>
  </div>
</section>

<section class="section article-section">
  <div class="section-kicker"><span>INTERFAZ MATLAB</span><span class="kicker-line"></span><span>SIMULINK ↔ ROBODK</span></div>
  <div class="report-section-content standalone-content">
    <h2>Funciones de conexión y control</h2>
    <div class="method-table">
      <details class="source-detail"><summary><code>RoboDK_getRobot_UR12e.m</code> · conexión persistente</summary><pre class="code-snippet"><code>function robot_item = RoboDK_getRobot_UR12e()
    persistent RDK robot
    if isempty(RDK) || isempty(robot) || ~robot.Valid()
        RDK = Robolink();
        RDK.setRunMode(1);
        robot = RDK.Item('UR12e');
        if robot.Valid() == 0
            error('No robot selected or available: verifique que UR12e exista en RoboDK');
        end
    end
    robot_item = robot;
end</code></pre></details>
      <details class="source-detail"><summary><code>RoboDK_Joints_UR12e.m</code> · lectura articular</summary><pre class="code-snippet"><code>function q = RoboDK_Joints_UR12e()
    robot = RoboDK_getRobot_UR12e();
    q = robot.Joints();
end</code></pre><p>La API devuelve el estado articular actual del robot; en esta interfaz se expresa en grados.</p></details>
      <details class="source-detail"><summary><code>RoboDK_moveRobot_UR12e.m</code> · envío de articulaciones</summary><pre class="code-snippet"><code>function RoboDK_moveRobot_UR12e(q)
    robot = RoboDK_getRobot_UR12e();
    q_deg = rad2deg(q);
    robot.MoveJ(q_deg);
end</code></pre><p>Convierte el vector q que entrega Simulink de radianes a grados antes de llamar a MoveJ.</p></details>
      <details class="source-detail"><summary><code>RoboDK_gripper.m</code> · apertura y sujeción</summary><pre class="code-snippet"><code>function RoboDK_gripper(apertura_mm, estado_agarre)
persistent RDK gripper cafetera ref_cafetera pose_caf_ini
persistent vaso ref_vaso pose_vaso_ini ref_entrega

if isempty(RDK) || ~gripper.Valid() || ~vaso.Valid()
    RDK = Robolink;
    gripper = RDK.Item('RobotiQ 2F-140 Gripper (Mechanism)');
    cafetera = RDK.Item('cafetera', RDK.ITEM_TYPE_OBJECT);
    ref_cafetera = RDK.Item('Referencia_Cafetera');
    vaso = RDK.Item('vaso', RDK.ITEM_TYPE_OBJECT);
    ref_vaso = RDK.Item('Referencia_Vaso');
    ref_entrega = RDK.Item('Posicionar vaso');
    pose_caf_ini = cafetera.Pose();
    pose_vaso_ini = vaso.Pose();
end

gripper.setJoints(apertura_mm);
if estado_agarre == -1
    cafetera.setParentStatic(ref_cafetera);
    cafetera.setPose(pose_caf_ini);
    vaso.setParentStatic(ref_vaso);
    vaso.setPose(pose_vaso_ini);
elseif estado_agarre == 1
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
end</code></pre><div class="state-key"><span>−1 reinicio</span><span>1 tomar cafetera</span><span>2 soltar cafetera</span><span>3 tomar vaso</span><span>4 soltar vaso en entrega</span></div></details>
    </div>
  </div>
</section>

<section class="section article-section">
  <div class="section-kicker"><span>DIAGNÓSTICO</span><span class="kicker-line"></span><span>FALLOS Y SOLUCIONES</span></div>
  <div class="data-table-wrap"><table class="data-table">
    <thead><tr><th>Síntoma</th><th>Causa</th><th>Medida aplicada</th></tr></thead>
    <tbody>
      <tr><td><code>Invalid item provided</code> en AttachClosest / MoveJ</td><td>La pinza es un mecanismo auxiliar (type 2), no un ítem Tool válido para esos comandos.</td><td>Accionar dedos con <code>setJoints</code> y sujetar objetos con <code>setParentStatic</code>.</td></tr>
      <tr><td>Giro de 360° o teletransporte de muñeca</td><td>Cambio simultáneo de pose, singularidad <code>S₅ ≈ 0</code> o salto de cuadrante en <code>atan2</code>.</td><td>Trasladar con orientación fija; rotar en punto fijo mediante polinomio quíntico; normalizar <code>q₁</code>.</td></tr>
      <tr><td>Auto-colisión del codo al salir de Home</td><td>Interpolar la base directamente de 0° a cerca de −180° mientras el brazo se pliega.</td><td>Dividir salida en dos fases: giro de base en alto a −90° (0–2.5 s), luego descenso (2.5–5 s).</td></tr>
      <tr><td>Objetos desacomodados al detener simulación</td><td>La interrupción impide ejecutar los eventos normales de liberación.</td><td>Evento inicial −1 en t &lt; 0.25 s: restaurar objetos a marcos y poses guardados.</td></tr>
    </tbody>
  </table></div>
</section>

<section class="section article-section">
  <div class="section-kicker"><span>ARTEFACTOS DEL MODELO</span><span class="kicker-line"></span><span>REPRODUCIBILIDAD</span></div>
  <div class="article-grid">
    <h2>Modelo y<br><span class="serif-italic">verificación.</span></h2>
    <div class="prose">
      <p>La arquitectura y las funciones descritas identifican el modelo como <code>Control_UR12e.slx</code>. El archivo Simulink original no está incluido entre los archivos disponibles; por tanto, el diagrama interactivo de la portada reconstruye las señales y responsabilidades funcionales, pero no puede afirmar fidelidad de máscaras, parámetros internos, coordenadas ni cableado gráfico exacto.</p>
      <p>Para validar una copia exacta del diagrama y mostrar el interior completo de cada subsistema, hace falta incorporar el <code>.slx</code>. Mientras tanto, los paneles interactivos distinguen entre descripción de funcionamiento y extractos de código documentados.</p>
      <a class="underlined-link" href="{{ '/' | relative_url }}#arquitectura">Volver al diagrama interactivo <span aria-hidden="true">↗</span></a>
    </div>
  </div>
</section>
<section class="page-next"><a href="{{ '/proyecto/' | relative_url }}"><span>SECCIÓN ANTERIOR · 01</span><strong>Descripción del sistema <span aria-hidden="true">↗</span></strong></a></section>
