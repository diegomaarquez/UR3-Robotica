---
layout: default
title: Cinemática y trayectorias
description: Parámetros Denavit-Hartenberg, cinemática directa e inversa analítica y planificación quíntica del UR12e.
permalink: /trayectorias/
---
<section class="page-hero">
  <p class="eyebrow"><span class="status-dot"></span> 02 / MODELO CINEMÁTICO</p>
  <h1>Cinemática y<br><span class="highlight">trayectorias.</span></h1>
  <p>Modelo geométrico del UR12e con el TCP de la pinza, solución analítica de posición y orientación e interpolación quíntica de waypoints.</p>
</section>

<section class="section article-section">
  <div class="section-kicker"><span>PARÁMETROS DH</span><span class="kicker-line"></span><span>CONVENCIÓN ESTÁNDAR · METROS Y RADIANES</span></div>
  <div class="prose wide-prose">
    <p>El modelo usa la convención Denavit–Hartenberg estándar. Para el último eje se suma la distancia de la brida y el TCP calibrado: <code>d₆ = 0.11655 + 0.163 = 0.27955 m</code>. Así, el marco final coincide con el centro de agarre entre las almohadillas.</p>
  </div>
  <div class="data-table-wrap">
    <table class="data-table">
      <thead><tr><th>i</th><th>Articulación</th><th>dᵢ [m]</th><th>aᵢ [m]</th><th>αᵢ [rad]</th><th>Descripción</th></tr></thead>
      <tbody>
        <tr><td>1</td><td>θ₁ · Base</td><td>0.18070</td><td>0</td><td>+π/2</td><td>Base a hombro</td></tr>
        <tr><td>2</td><td>θ₂ · Hombro</td><td>0</td><td>−0.61270</td><td>0</td><td>Upper arm</td></tr>
        <tr><td>3</td><td>θ₃ · Codo</td><td>0</td><td>−0.57155</td><td>0</td><td>Forearm</td></tr>
        <tr><td>4</td><td>θ₄ · Muñeca 1</td><td>0.17415</td><td>0</td><td>+π/2</td><td>Offset lateral de muñeca</td></tr>
        <tr><td>5</td><td>θ₅ · Muñeca 2</td><td>0.11985</td><td>0</td><td>−π/2</td><td>Cruce axial de muñeca</td></tr>
        <tr><td>6</td><td>θ₆ · Muñeca 3</td><td>0.27955</td><td>0</td><td>0</td><td>Brida + TCP RobotiQ</td></tr>
      </tbody>
    </table>
  </div>
</section>

<section class="section article-section">
  <div class="section-kicker"><span>CINEMÁTICA DIRECTA</span><span class="kicker-line"></span><span>DE q A LA POSE DEL TCP</span></div>
  <div class="article-grid">
    <h2>Transformaciones<br><span class="serif-italic">homogéneas.</span></h2>
    <div class="prose">
      <p>Cada par de eslabones consecutivos se relaciona con la matriz DH estándar:</p>
      <div class="equation-block"><code>Tᵢ₋₁,ᵢ =<br>[ cos θᵢ   −sin θᵢ cos αᵢ   sin θᵢ sin αᵢ   aᵢ cos θᵢ ]<br>[ sin θᵢ    cos θᵢ cos αᵢ  −cos θᵢ sin αᵢ   aᵢ sin θᵢ ]<br>[   0             sin αᵢ            cos αᵢ          dᵢ   ]<br>[   0               0                 0             1   ]</code></div>
      <p>La transformación de base al TCP es el producto <code>T₀₆ = T₀₁ T₁₂ T₂₃ T₃₄ T₄₅ T₅₆</code>. La submatriz de rotación entrega <code>R = [n, o, a]</code>; la columna de traslación entrega <code>p = [x, y, z]ᵀ</code>.</p>
    </div>
  </div>
</section>

<section class="section article-section">
  <div class="section-kicker"><span>CINEMÁTICA INVERSA</span><span class="kicker-line"></span><span>ORDEN GEOMÉTRICO DE SOLUCIÓN</span></div>
  <div class="prose wide-prose">
    <p>La función <code>cin_inv(px, py, pz, t)</code> recibe la posición deseada y el tiempo para seleccionar la orientación objetivo. La orientación se expresa mediante los vectores unitarios <code>n</code>, <code>o</code> y <code>a</code>. La solución devuelve seis ángulos articulares en radianes.</p>
  </div>
  <div class="equation-steps">
    <article><span>01</span><div><h3>Centro de muñeca · base q₁</h3><code>q₁ = atan2(pᵧ − aᵧd₆, pₓ − aₓd₆)<br>− atan2(−d₄, √((pₓ − aₓd₆)² + (pᵧ − aᵧd₆)² − d₄²))</code></div></article>
    <article><span>02</span><div><h3>Muñeca q₅ y giro de herramienta q₆</h3><code>S₅ = √((−sin q₁ nₓ + cos q₁ nᵧ)² + (−sin q₁ oₓ + cos q₁ oᵧ)²)<br>q₅ = atan2(S₅, sin q₁ aₓ − cos q₁ aᵧ)<br>q₆ = atan2((−sin q₁ oₓ + cos q₁ oᵧ)/S₅, (sin q₁ nₓ − cos q₁ nᵧ)/S₅)</code></div></article>
    <article><span>03</span><div><h3>Orientación de muñeca y proyección planar</h3><code>q₂₃₄ = atan2(−a_z/S₅, −(cos q₁ aₓ + sin q₁ aᵧ)/S₅)<br>B₁ = cos q₁ pₓ + sin q₁ pᵧ − d₅ sin(q₂₃₄) + d₆ cos(q₂₃₄) S₅<br>B₂ = p_z − d₁ + d₅ cos(q₂₃₄) + d₆ sin(q₂₃₄) S₅</code></div></article>
    <article><span>04</span><div><h3>Hombro q₂, codo q₃ y muñeca q₄</h3><code>A = −2 B₂ a₂; B = 2 B₁ a₂<br>C = B₁² + B₂² + a₂² − a₃²<br>q₂ = atan2(B,A) − atan2(C, √(A² + B² − C²))<br>q₂₃ = atan2((B₂ − a₂ sin q₂)/a₃, (B₁ − a₂ cos q₂)/a₃)<br>q₃ = q₂₃ − q₂; q₄ = q₂₃₄ − q₂₃</code></div></article>
  </div>
  <p class="note-box"><strong>Consideración numérica:</strong> la singularidad de muñeca <code>S₅ ≈ 0</code> y los cambios de cuadrante de <code>atan2</code> pueden producir saltos articulares. El diseño evita combinar traslaciones largas con rotaciones de muñeca y normaliza la solución de <code>q₁</code>.</p>
</section>

<section class="section article-section">
  <div class="section-kicker"><span>PLANIFICACIÓN QUÍNTICA</span><span class="kicker-line"></span><span>CONTINUIDAD EN LOS WAYPOINTS</span></div>
  <div class="article-grid">
    <h2>Movimiento suave<br>entre <span class="serif-italic">poses.</span></h2>
    <div class="prose">
      <p>Para cada coordenada cartesiana o angular se interpola entre <code>t₀</code> y <code>tᶠ</code> con un polinomio de quinto orden. Las condiciones de frontera fijan posición, velocidad y aceleración en ambos extremos:</p>
      <div class="equation-block"><code>x(t) = a₅t⁵ + a₄t⁴ + a₃t³ + a₂t² + a₁t + a₀<br>x(t₀)=x₀, v(t₀)=0, a(t₀)=0<br>x(tᶠ)=xᶠ, v(tᶠ)=0, a(tᶠ)=0</code></div>
      <p>Los seis coeficientes se obtienen resolviendo <code>A c = b</code>, con:</p>
      <div class="equation-block"><code>A = [ t₀⁵ t₀⁴ t₀³ t₀² t₀ 1 ]<br>    [ 5t₀⁴ 4t₀³ 3t₀² 2t₀ 1 0 ]<br>    [ 20t₀³ 12t₀² 6t₀ 2 0 0 ]<br>    [ tᶠ⁵ tᶠ⁴ tᶠ³ tᶠ² tᶠ 1 ]<br>    [ 5tᶠ⁴ 4tᶠ³ 3tᶠ² 2tᶠ 1 0 ]<br>    [ 20tᶠ³ 12tᶠ² 6tᶠ 2 0 0 ]</code></div>
      <p>Esta interpolación produce velocidad y aceleración nulas en los puntos de paso, reduciendo discontinuidades dinámicas.</p>
    </div>
  </div>
</section>

<section class="section article-section">
  <div class="section-kicker"><span>CAMBIOS DE ORIENTACIÓN</span><span class="kicker-line"></span><span>ROTAR EN POSICIÓN FIJA</span></div>
  <div class="data-table-wrap"><table class="data-table">
    <thead><tr><th>Ventana [s]</th><th>Operación de orientación</th><th>Estrategia</th></tr></thead>
    <tbody>
      <tr><td>Antes de 20</td><td>Orientación horizontal hacia −X</td><td>Fija durante aproximación y traslado.</td></tr>
      <tr><td>20–21.5</td><td>−X → −Y</td><td>Giro quíntico sobre eje vertical, manteniendo posición.</td></tr>
      <tr><td>21.5–24.5</td><td>Inclinación de vertido a 45° y retorno</td><td>Rampa quíntica, pausa y enderezado; compensación de boquilla.</td></tr>
      <tr><td>24.5–26</td><td>−Y → −X</td><td>Giro quíntico antes de reanudar el traslado.</td></tr>
      <tr><td>39.5–46.5</td><td>Reorientación sobre el vaso</td><td>Giro en alto hacia una postura libre de colisiones con la barra.</td></tr>
      <tr><td>47.5–64.5</td><td>Traslado del vaso nivelado</td><td>Mantener la base horizontal durante elevación y transporte.</td></tr>
    </tbody>
  </table></div>
</section>
<section class="page-next"><a href="{{ '/documentacion/' | relative_url }}"><span>SIGUIENTE · 03</span><strong>Ejecución y validación <span aria-hidden="true">↗</span></strong></a></section>
