---
layout: default
title: Sistema y arquitectura
description: Descripción de la celda barista UR12e, la evolución del control y la jerarquía de la escena RoboDK.
permalink: /proyecto/
---
<section class="page-hero">
  <p class="eyebrow"><span class="status-dot"></span> 01 / SISTEMA Y ARQUITECTURA</p>
  <h1>Celda de servicio<br><span class="highlight">robotizada.</span></h1>
  <p>Manipulador UR12e de seis grados de libertad, pinza RobotiQ 2F-140 y escena de trabajo en RoboDK, coordinados desde Simulink y MATLAB.</p>
</section>

<section class="section article-section">
  <div class="section-kicker"><span>OBJETIVO FUNCIONAL</span><span class="kicker-line"></span><span>CICLO DE SERVICIO</span></div>
  <div class="article-grid">
    <h2>De la cafetera<br>a la <span class="serif-italic">entrega.</span></h2>
    <div class="prose">
      <p>El sistema automatiza una rutina de preparación y entrega. El UR12e parte de Home, toma una jarra por el asa, la traslada sobre un vaso y realiza la inclinación de vertido. Después devuelve y libera la jarra, agarra el vaso, lo transporta hasta una zona de entrega y retorna a Home.</p>
      <p>La simulación visual se ejecuta en RoboDK. Simulink genera referencias cartesianas y articulares; funciones MATLAB conectan el modelo con el robot y el mecanismo de pinza mediante la API Robolink. El archivo conserva algunas etiquetas gráficas históricas «UR3», aunque las funciones y parámetros cinemáticos corresponden al UR12e.</p>
      <p>La arquitectura separa la generación de posición cartesiana, la orientación por fase, el cálculo articular y los eventos de agarre; algunas rotaciones coinciden con traslaciones mientras otras se ejecutan con el TCP fijo para reducir interferencias con la barra.</p>
    </div>
  </div>
</section>

<section class="section detail-section">
  <div class="section-kicker"><span>EVOLUCIÓN DEL CONTROL</span><span class="kicker-line"></span><span>DECISIONES DE DISEÑO</span></div>
  <div class="detail-grid">
    <article><span class="detail-number">01 / MODELO</span><h3>UR3 → UR12e</h3><p>La plantilla inicial se actualizó a la geometría DH del UR12e. Se añadió el desplazamiento del TCP hasta el punto de agarre de los dedos.</p></article>
    <article><span class="detail-number">02 / CINEMÁTICA</span><h3>Jacobiano → CI analítica</h3><p>El control diferencial original solo seguía posición y dejaba libre la orientación. Se sustituyó por cinemática inversa analítica con pose de orientación explícita.</p></article>
    <article><span class="detail-number">03 / PLANIFICACIÓN</span><h3>Trasladar y rotar</h3><p>La posición y la orientación se conmutan por fases temporales, usando interpolación quíntica para reducir cambios bruscos y saltos de rama.</p></article>
  </div>
</section>

<section class="section article-section">
  <div class="section-kicker"><span>COMPONENTES</span><span class="kicker-line"></span><span>ESPECIFICACIÓN DE LA CELDA</span></div>
  <div class="detail-grid">
    <article><span class="detail-number">ROBOT</span><h3>UR12e</h3><p>Manipulador serial de seis articulaciones rotacionales. El vector articular se representa como q = [q₁ … q₆]ᵀ en radianes dentro de la cinemática.</p></article>
    <article><span class="detail-number">HERRAMIENTA</span><h3>RobotiQ 2F-140</h3><p>Pinza paralela con apertura controlada en milímetros. El ciclo usa 140 mm abierta, 40 mm al sujetar la cafetera y 60 mm al sujetar el vaso. El TCP calibrado añade 0.163 m desde la brida al centro de agarre.</p></article>
    <article><span class="detail-number">SIMULACIÓN</span><h3>RoboDK + Simulink</h3><p>RoboDK mantiene la escena y la cinemática visual; Simulink ejecuta la rutina temporal y MATLAB sirve de puente entre ambos entornos.</p></article>
  </div>
</section>

<section class="section article-section">
  <div class="section-kicker"><span>EJECUCIÓN SIMULADA</span><span class="kicker-line"></span><span>ESCENA Y MANIOBRAS</span></div>
  <div class="article-grid">
    <h2>Escena y<br><span class="serif-italic">maniobras.</span></h2>
    <div class="prose">
      <p>La vista general muestra la estación completa en RoboDK. Las capturas siguientes recorren tres momentos del ciclo: tomar la jarra, servir en el vaso y agarrar el vaso para su entrega.</p>
    </div>
  </div>
  <div class="simulation-gallery">
    <figure class="simulation-overview">
      <img src="{{ '/assets/images/planta-simulacion.png' | relative_url }}" alt="Vista general de la celda barista simulada en RoboDK, con el UR12e, la cafetera y la estación de servicio." width="2136" height="1200" loading="lazy">
      <figcaption><span>VISTA GENERAL</span>Estación completa de la simulación.</figcaption>
    </figure>
    <figure>
      <img src="{{ '/assets/images/tomando-jarra.png' | relative_url }}" alt="El UR12e sujeta la jarra por el asa con la pinza." width="1062" height="1197" loading="lazy">
      <figcaption><span>01 / TOMA</span>Agarre de la jarra por el asa.</figcaption>
    </figure>
    <figure>
      <img src="{{ '/assets/images/sirviendo-vaso.png' | relative_url }}" alt="El UR12e inclina la jarra sobre el vaso durante el vertido simulado." width="1258" height="1147" loading="lazy">
      <figcaption><span>02 / SERVIDO</span>Vertido de la jarra en el vaso.</figcaption>
    </figure>
    <figure>
      <img src="{{ '/assets/images/agarrando-vaso.png' | relative_url }}" alt="La pinza del UR12e agarra el vaso junto a la estación de servicio." width="1184" height="1179" loading="lazy">
      <figcaption><span>03 / ENTREGA</span>Agarre del vaso para trasladarlo.</figcaption>
    </figure>
  </div>
</section>

<section class="section article-section">
  <div class="section-kicker"><span>JERARQUÍA DE ESCENA</span><span class="kicker-line"></span><span>ÁRBOL DE ÍTEMS ROBODK</span></div>
  <div class="article-grid">
    <h2>Referencias<br>y <span class="serif-italic">objetos.</span></h2>
    <div class="prose">
      <p>Los scripts buscan elementos mediante nombres exactos con <code>RDK.Item('NombreExacto')</code>. Los objetos manipulables se organizan bajo marcos de referencia estables para que al sujetar y soltar conserven su pose local.</p>
      <pre class="code-snippet"><code>New Station
└── UR12e Base
    ├── UR12e
    │   └── RobotiQ 2F-140 Gripper (Mechanism)
    ├── Referencia_Cafetera
    │   └── cafetera
    ├── Referencia_Vaso
    │   └── vaso
    ├── Posicionar vaso
    └── CafeteriaStarbuck_Dani</code></pre>
      <p class="code-caption">Árbol lógico de la estación. Los identificadores deben coincidir exactamente con los nombres consultados por los scripts.</p>
    </div>
  </div>
</section>

<section class="section detail-section">
  <div class="section-kicker"><span>INTERACCIÓN DE OBJETOS</span><span class="kicker-line"></span><span>PINZA Y REFERENCIAS</span></div>
  <div class="detail-grid">
    <article><span class="detail-number">APERTURA</span><h3>Escala de pinza</h3><p>El bloque usa 140 mm abierta, 40 mm para la cafetera y 60 mm para el vaso. El mecanismo se acciona con <code>gripper.setJoints(apertura_mm)</code>.</p></article>
    <article><span class="detail-number">AGARRE</span><h3>Jarra y vaso</h3><p>Los eventos 1 y 3 cambian el padre del objeto a la pinza con <code>setParentStatic(gripper)</code>; los eventos 2 y 4 lo devuelven a su referencia o a la zona de entrega.</p></article>
    <article><span class="detail-number">ESTACIÓN</span><h3>Recuperación manual</h3><p>El código no implementa un evento de reinicio ni restaura poses iniciales guardadas. Si se detiene el ciclo antes de liberar los objetos, hay que reubicarlos en RoboDK antes de volver a ejecutar.</p></article>
  </div>
</section>
<section class="page-next"><a href="{{ '/trayectorias/' | relative_url }}"><span>SIGUIENTE · 02</span><strong>Modelo cinemático y trayectorias <span aria-hidden="true">↗</span></strong></a></section>
