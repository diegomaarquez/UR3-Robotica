---
layout: default
title: Trayectorias
description: Metodología de planificación del movimiento para un robot manipulador UR3.
permalink: /trayectorias/
---
<section class="page-hero">
  <p class="eyebrow"><span class="status-dot"></span> 02 / METODOLOGÍA</p>
  <h1>Planificación<br>del <span class="highlight">movimiento.</span></h1>
  <p>Formulación del problema de planificación y descripción del proceso para conectar las configuraciones objetivo del manipulador.</p>
</section>
<section class="section article-section">
  <div class="section-kicker"><span>FUNDAMENTO</span><span class="kicker-line"></span><span>CONFIGURACIÓN Y TRAYECTORIA</span></div>
  <div class="article-grid">
    <h2>Del estado inicial<br>a la <span class="serif-italic">configuración final.</span></h2>
    <div class="prose">
      <p>Una trayectoria describe cómo evoluciona el movimiento entre una configuración inicial y una final. En un manipulador, no basta con especificar dónde termina el efector: también importa el camino que recorre.</p>
      <p>Para abordar la tarea, se identifican las poses necesarias, se considera el entorno y se selecciona una estrategia de planificación compatible con las herramientas utilizadas en la práctica.</p>
      <p>La solución debe revisarse en simulación o en el entorno de trabajo antes de su ejecución. Los parámetros, algoritmos y resultados específicos se incorporarán aquí cuando queden definidos en la práctica.</p>
    </div>
  </div>
</section>
<section class="section trajectory-section">
  <div class="section-kicker"><span>SECUENCIA DE REFERENCIA</span><span class="kicker-line"></span><span>ESQUEMA CONCEPTUAL</span></div>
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
