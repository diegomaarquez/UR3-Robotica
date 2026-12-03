---
layout: default
title: Trayectorias
description: Cómo se plantea la planificación del movimiento para el UR3 barista.
permalink: /trayectorias/
---
<section class="page-hero">
  <p class="eyebrow"><span class="status-dot"></span> 02 / PLANIFICACIÓN</p>
  <h1>El camino<br>hacia el <span class="highlight">café.</span></h1>
  <p>La planificación conecta una tarea cotidiana con un problema de movimiento en robótica.</p>
</section>
<section class="section article-section">
  <div class="section-kicker"><span>EL PROCESO</span><span class="kicker-line"></span><span>PENSAR ANTES DE MOVER</span></div>
  <div class="article-grid">
    <h2>De la pose<br>al <span class="serif-italic">recorrido.</span></h2>
    <div class="prose">
      <p>Una trayectoria describe cómo evoluciona el movimiento entre una configuración inicial y una final. En un manipulador, no basta con especificar dónde termina el efector: también importa el camino que recorre.</p>
      <p>Para abordar la tarea, se identifican las poses necesarias, se considera el entorno y se selecciona una estrategia de planificación compatible con las herramientas utilizadas en la práctica.</p>
      <p>La solución debe revisarse en simulación o en el entorno de trabajo antes de su ejecución. Los parámetros, algoritmos y resultados específicos se incorporarán aquí cuando queden definidos en la práctica.</p>
    </div>
  </div>
</section>
<section class="section trajectory-section">
  <div class="section-kicker"><span>UNA SECUENCIA POSIBLE</span><span class="kicker-line"></span><span>ESQUEMA CONCEPTUAL</span></div>
  <div class="trajectory-board">
    <div class="trajectory-path" aria-hidden="true"><span class="path-dot dot-a"></span><span class="path-dot dot-b"></span><span class="path-dot dot-c"></span><span class="path-dot dot-d"></span></div>
    <div class="trajectory-stops">
      <div><span class="stop-id">A</span><strong>Inicio</strong><small>Pose inicial</small></div>
      <div><span class="stop-id">B</span><strong>Aproximación</strong><small>Acercarse al objetivo</small></div>
      <div><span class="stop-id">C</span><strong>Interacción</strong><small>Realizar la tarea</small></div>
      <div><span class="stop-id">D</span><strong>Retirada</strong><small>Finalizar el recorrido</small></div>
    </div>
    <p class="board-note">Esquema ilustrativo · la secuencia real depende de la implementación de la práctica.</p>
  </div>
</section>
<section class="page-next"><a href="{{ '/documentacion/' | relative_url }}"><span>SIGUIENTE · 03</span><strong>Documentación <span aria-hidden="true">↗</span></strong></a></section>
