# Cribado de calidad de datos (ayuda en español)

> Versión en español de la ayuda que jamovi muestra en su panel de ayuda
> (`jamovi/docs/dqscreen.md`, en inglés). Se mantiene al día con ella. El
> texto didáctico fijo vive aquí y en el panel de ayuda, no en los resultados;
> el informe conserva solo lo que depende de los datos y de las opciones
> (decisión del 2026-12-13).

## Qué hace DataQualityLab

Revisa los datos de un cuestionario antes de analizarlos, dentro de cada
dimensión (subescala) que usted declare. Revisa cuatro bloques:

- **Integridad del archivo de datos**: valores perdidos por ítem y por
  persona, puntajes fuera de rango y no enteros, códigos sospechosos (-99,
  999…) que representan valores perdidos, ID duplicados y filas idénticas,
  ítems sin varianza, categorías escasas y efectos de suelo y techo.
- **Respuesta descuidada**: rachas largas de la misma respuesta (longstring),
  muy poca variación (variabilidad intraindividual de respuesta, IRV),
  desacuerdo entre las mitades par e impar de las dimensiones (consistencia
  par-impar) o entre ítems que deberían coincidir (sinónimos y antónimos
  psicométricos), un patrón de respuesta lejano al resto (distancia de
  Mahalanobis), ítems de atención fallados y tiempos demasiado cortos para
  leer los ítems.
- **Ajuste persona**: patrones de respuesta que no encajan con cómo respondió
  el resto de la muestra a la dimensión (errores de Guttman normalizados Gp,
  U3p y lzp), con cortes simulados a partir de patrones que sí encajan.
- **Convergencia**: cuántas *familias* de señales marcan a cada persona y la
  prioridad de revisión que resulta.

Ningún índice por sí solo prueba que alguien respondió sin cuidado. Un índice
puede marcar a una persona atenta con un patrón inusual pero honesto, y dejar
pasar a una descuidada. Por eso el análisis cuenta familias de señales y
propone una **prioridad de revisión** (ninguna, baja, media, alta) en lugar
de un veredicto.

**Atípico no significa inválido.** El análisis nunca borra, imputa ni
recodifica un caso en sus datos. Marca, explica y puede guardar columnas (la
prioridad de revisión, el número de señales, un filtro propuesto y cada
índice) que puede usar como filtro de jamovi, para comparar sus resultados
con y sin los casos marcados (un análisis de sensibilidad).

> Versión en desarrollo: por ahora el análisis comprueba la declaración de
> dimensiones y muestra el resumen, las elecciones y el registro de
> reproducibilidad. Los bloques se agregan uno a uno.

## Cuándo usarlo

- Justo después de recoger los datos, antes de calcular puntuaciones,
  fiabilidad o cualquier modelo.
- Cuando una muestra en línea puede incluir personas desatentas, bots o
  envíos duplicados.
- Antes de excluir a nadie, para documentar qué casos se revisaron y por qué,
  y para informar la decisión en la sección de Método.

## Antes de empezar

- **Declare las dimensiones.** Ponga los ítems de cada dimensión en su propio
  cuadro, en el orden del cuestionario (longstring y la consistencia
  par-impar usan ese orden). Si el instrumento mide una sola dimensión,
  declare solo esa. Cada ítem pertenece a una sola dimensión: todo índice de
  consistencia, ajuste y atipicidad se calcula dentro de una dimensión, nunca
  sobre el conjunto mezclado de ítems.
- **Indique los ítems redactados en negativo.** Los ítems que indique se
  invierten (puntaje válido más bajo + más alto − puntaje) antes de calcular
  los índices de consistencia y de ajuste persona; si no indica ninguno,
  todos se tratan como positivos. Longstring usa siempre las respuestas en
  bruto, tal como las vio la persona. Un ítem negativo sin invertir hace que
  personas atentas parezcan inconsistentes.
- **Revise el rango válido de puntajes** (Datos): el puntaje más bajo y el
  más alto del formato de respuesta que vieron las personas (1 a 5 por
  defecto). Se aplica a todas las dimensiones. Si una dimensión usa otro
  formato, escriba su rango propio bajo su nombre (por ejemplo 1-8 o 0 a
  10); si no, deje la casilla vacía. Un puntaje fuera del rango se cuenta
  como fuera de rango y se trata como perdido, así que un rango demasiado
  estrecho convierte respuestas válidas en errores.

## Supuestos y precauciones

- **Las dimensiones cortas dan índices inestables.** Las dimensiones con
  menos de 4 ítems quedan fuera de la consistencia par-impar, y las de menos
  de 6 ítems, del ajuste persona. La consistencia par-impar necesita al menos
  3 dimensiones, porque correlaciona las mitades par e impar de cada persona
  a través de las dimensiones.
- **La consistencia par-impar supone que cada dimensión es unidimensional.**
  Si una dimensión mezcla dos constructos, el índice pierde sentido.
- **La distancia de Mahalanobis necesita suficientes personas.** Con menos de
  5 personas por ítem, la matriz de covarianzas es inestable.
- **Los sinónimos y antónimos psicométricos necesitan pares muy
  correlacionados.** Con menos de 3 pares por encima del criterio, el índice
  no se calcula.
- **El ajuste persona necesita patrones completos.** Las personas con ítems
  perdidos en una dimensión aparecen como *No evaluable* en esa dimensión.

## Opciones

### Dimensiones y variables

- **Dimensiones**: un cuadro por dimensión, con su nombre, su rango válido
  propio solo si difiere del general (por ejemplo 1-8) y sus ítems.
  **Agregar dimensión** crea otra.
- **Ítems redactados en negativo (invertidos)**: los ítems que se invierten
  antes de los índices de consistencia y de ajuste persona.
- **ID de la persona** (opcional): para encontrar ID duplicados y etiquetar
  los casos.
- **Ítems de atención** (opcional): cada ítem de atención con su respuesta o
  respuestas correctas, escritas como números separados por comas (5, o 4,
  5).
- **Tiempo de respuesta** (opcional): tiempo total en segundos.

### Contenido del informe

Hallazgos clave, Acerca de sus elecciones, Párrafo de método y el Registro de
reproducibilidad (con Código R autocontenido, que incluye las funciones
propias del módulo para que el código corra sin DataQualityLab instalado).

### Datos

Los puntajes válidos más bajo y más alto, que se aplican a toda dimensión
sin rango propio, y los códigos que representan valores perdidos. Estos códigos se cuentan como sospechosos y se tratan como
perdidos; nunca se modifican en sus datos.

### Integridad

El porcentaje de ítems perdidos a partir del cual se marca a una persona
(20 %), el porcentaje por debajo del cual una categoría de respuesta es
escasa (5 %) y el porcentaje en el puntaje más bajo o más alto a partir del
cual un ítem muestra efecto suelo o techo (15 %; Terwee et al., 2007).

### Calidad de respuesta

Cada índice se puede activar o desactivar, con su umbral:

| Índice | Marca a la persona cuando | Fuente |
|---|---|---|
| Longstring | la racha más larga de respuestas idénticas en una dimensión llega a la mitad de sus ítems | Curran (2016) |
| IRV bajo | la desviación típica de sus respuestas es 0 en una dimensión de 6 ítems o más | Dunn et al. (2018) |
| IRV alto (opcional) | supera en más de 2,5 desviaciones típicas la media | Marjanovic et al. (2015) |
| Consistencia par-impar | es menor que 0,30 | Johnson (2005); Curran (2016) |
| Sinónimos psicométricos | la correlación intrapersonal en pares con r ≥ 0,60 es menor que 0 | Meade y Craig (2012) |
| Antónimos psicométricos | la correlación intrapersonal en pares con r ≤ −0,60 es mayor que 0 | Meade y Craig (2012) |
| D² de Mahalanobis | su p en χ² (gl = ítems) es menor que 0,001 | Tabachnick y Fidell (2019) |
| Ítems de atención | falla uno o más | Meade y Craig (2012) |
| Tiempo de respuesta | menos de 2 segundos por ítem | Huang et al. (2012) |

### Ajuste persona

Apagado por defecto, porque sus cortes simulados son la parte lenta del
análisis. **Estadísticos**: errores de Guttman normalizados (Gp) y U3p, que
no necesitan modelo (Emons, 2008), y lzp, calculado con un modelo de
respuesta al ítem ajustado a cada dimensión (Drasgow et al., 1985).
**Corte**: simulado a partir de patrones que encajan (1000 réplicas, nivel de
la cola 0,05, como en PerFit; Tendeiro et al., 2016) o fijo (lzp menor que
−1,645). La **Semilla** hace reproducible la simulación.

### Decisión

Cuántas familias de señales dan prioridad media (2) y alta (3), y si la
tabla de casos lista solo a las personas marcadas o a todas.

### Gráficos y Ajustes de gráficos

La distribución de cada índice con su umbral, las personas por número de
familias de señales, el gráfico Q-Q de Mahalanobis y el solape entre reglas.
Los ajustes (tamaño, puntos, líneas, leyenda, etiquetas de ejes) se aplican a
todos los gráficos; los colores siguen el tema y la paleta de jamovi.

## Resultados

### Resumen del análisis

Personas, dimensiones e ítems declarados, los ítems de cada dimensión, el
rango válido, los ítems invertidos, los códigos de perdidos y, si los hay, el
ID, los ítems de atención y el tiempo. Léalo primero: una declaración
equivocada cambia todas las demás tablas.

### Avisos metodológicos

Aparecen solo cuando una precaución aplica a sus datos y opciones: una
dimensión demasiado corta para un índice, muy pocas dimensiones para la
consistencia par-impar, muy pocas personas para Mahalanobis o muy pocos pares
de sinónimos.

### Integridad

**Integridad por ítem.** Una fila por ítem. *Perdidos (%)* cuenta toda
respuesta que no se puede usar: celdas vacías, códigos de perdido, puntajes
fuera de rango y texto que no es un número. *Fuera de rango* y *Códigos
sospechosos* desglosan ese conteo, para distinguir un error de digitación (un
7 en una escala de 1 a 5) de un código declarado (-99). *No enteros* cuenta
puntajes como 2.5, que un ítem Likert no debería tener; se conservan como
respuestas. *DT*, *Categoría modal*, *Suelo* y *Techo* se calculan solo sobre
las respuestas utilizables. *Categorías escasas* lista las categorías que
eligió menos del 5 % de las personas, incluidas las no usadas (solo en rangos
de hasta 11 categorías). *Marca* nombra lo que merece una mirada.

Cómo leerla: un suelo o techo por encima del 15 % (Terwee et al., 2007)
significa que el ítem distingue mal a las personas en ese extremo; describe
al ítem, no a las personas, y nunca es una señal contra nadie. Las categorías
escasas vuelven inestables los modelos politómicos de ajuste persona. Los
puntajes fuera de rango y el texto casi siempre son problemas de digitación:
corríjalos en los datos antes de leer los demás bloques. Lectura errónea
frecuente: un porcentaje modal alto no es un error por sí mismo; puede
reflejar un constructo en el que casi todos coinciden.

**Ítems perdidos por persona.** Cuántas personas no pierden ningún ítem,
cuántas hasta la mitad del umbral, hasta el umbral y por encima del umbral
(20 % por defecto, señaladas). La nota al pie lista las filas señaladas. Sus
índices en los bloques siguientes descansan en menos respuestas; léalos con
cuidado.

**ID duplicados y filas idénticas.** Filas que comparten un ID de persona
(si se declaró uno) y grupos de filas con la misma respuesta en todos los
ítems declarados. Se excluyen las filas sin ninguna respuesta, porque ya
cuentan como perdidas. Un duplicado puede ser un envío doble, una fila de
prueba o un error de digitación; la tabla solo señala las filas, y la
decisión es suya.

**Ítems sin variabilidad.** Aparece solo si algún ítem tiene un único valor
entre sus respuestas utilizables. Ese ítem no puede ordenar a las personas,
no aporta nada a ningún índice de su dimensión y suele indicar un error de
codificación o de exportación.

### Calidad de respuesta *(llega en una próxima versión de desarrollo)*

Para cada índice y dimensión: media, DT, mínimo, percentil 5, mediana,
percentil 95, máximo, el umbral aplicado y el porcentaje de marcados. Un
porcentaje muy por encima del 5 al 10 % suele indicar un umbral que no se
ajusta al formato de respuesta, no una muestra de personas descuidadas. Los
pares usados para sinónimos y antónimos se listan con sus correlaciones.

### Ajuste persona *(llega en una próxima versión de desarrollo)*

Para cada dimensión y estadístico: las personas evaluables, media, DT, el
corte y su origen, y el porcentaje de marcados. Gp y U3p altos y lzp bajo
indican un patrón que no encaja con el orden de los ítems en la muestra:
respuesta descuidada, pero también un ítem mal entendido, respuestas al azar
o una persona a la que la dimensión se aplica de otra forma.

### Convergencia *(llega en una próxima versión de desarrollo)*

**Familias, no índices.** Las señales se cuentan por familia: integridad,
invariancia (longstring, IRV bajo), inconsistencia (par-impar, sinónimos,
antónimos), atipicidad (Mahalanobis, IRV alto), ajuste persona, atención y
tiempo. Longstring e IRV bajo miden lo mismo, y Gp y U3p correlacionan muy
alto, así que contarlos por separado inflaría la evidencia. Cada familia
suma como máximo una señal: 0 familias, ninguna prioridad; 1, baja; 2,
media; 3 o más, alta. Una sola regla nunca da prioridad alta.

La tabla de casos muestra los índices de cada persona, el número de familias
de señales, la prioridad de revisión y las reglas activadas. Las demás tablas
muestran cuántas personas marca cada regla, con qué frecuencia dos reglas
marcan a las mismas personas (con el coeficiente phi) y las combinaciones más
frecuentes.

**Qué hacer con una prioridad alta.** Mire las respuestas de la persona, no
solo los índices. Decida, e informe, si mantiene o excluye estos casos; el
informe más seguro muestra los resultados principales con y sin ellos.

### Hallazgos clave, Acerca de sus elecciones, Interpretación aplicada

Escritos a partir de sus resultados y opciones: qué se encontró, por qué
importa y qué hacer a continuación. *Acerca de sus elecciones* explica cada
decisión seleccionada y cuándo convendría otra.

### Párrafo de método y Reproducibilidad

Un párrafo para la sección de Método de un informe, llenado con sus
resultados, y las versiones del software, las semillas y el código R
equivalente de esta ejecución. La decisión de mantener o excluir casos queda
entre corchetes: es suya.

## Referencias

Las referencias completas, en formato APA 7, están en la versión en inglés
(`jamovi/docs/dqscreen.md`) y en `docs/Bibliography.md`.
