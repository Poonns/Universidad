:-[firerobot].

/* Predicates that this particular agent will use */
:-dynamic fact/1.
:-dynamic fire/1.
:-dynamic obstacles/1.
:-dynamic world_size/1.

/* Usually, we want all of them clean before starting... */
things_to_vanish([(fact,1),(fire,1),(obstacles,1),(world_size,1)]).

/* Facts that we want to be true before starting... */
initial_facts([at_start]).

/* This is the list of action that will be executed sequentially at the beginning of each cycle, even before than the test
   of the conditions in the LHS, so if these actions change the conditions, rule firing will be altered accordingly.
   The actions must be prolog predicates to be invoked without arguments. */
starting_actions([read_sensors]).

/* Now, two things you must know:

   When the rule interpreter starts, the fact 'fact(at_start)' exists in the database so the condition
   at_start will succeed.
   Use it to set things up in one rule (the first to be applied) and then, erase it if you want (you SHOULD want...).

   Also, don't forget to add to the RHS of at least one rule the action insert(at_end) to
   let the robot (and the program) stop. Otherwise, your program will run forever...
*/

/* CONTROL: parada, muerte por bateria e inicializacion */

rule stop:
  [1: at_end]
  ==>
  [do([stop])].

rule suicide:
  [1: sensor(batt,dead)]
  ==>
  [insert(at_end)].

rule init:
  [1: at_start]
  ==>
  [eliminate(1),
   true_as_is(world_size(10)),
   true_as_is(obstacles([[2,3],[7,8],[6,3]])),
   insert(no_fire)
  ].

/* LIMPIEZA: borra estados que se han quedado colgados de otro modo */

rule limpiar_siguiendo:
  [1: siguiendo_linea,
   2: notin(modo_recarga)]
  ==>
  [eliminate(1)].

rule limpiar_cruzando:
  [1: cruzando,
   2: notin(modo_recarga)]
  ==>
  [eliminate(1)].

rule limpiar_esquivar:
  [1: esquivar,
   2: modo_recarga]
  ==>
  [eliminate(1)].

rule limpiar_fuera_linea:
  [1: modo_recarga,
   2: siguiendo_linea,
   3: sensor(cell, normal)]
  ==>
  [eliminate(2)].

rule limpiar_cruzando_normal:
  [1: modo_recarga,
   2: cruzando,
   3: sensor(cell, normal)]
  ==>
  [eliminate(2)].

/* BATERIA: decide cuando hay que volver a recargar */

rule fuego_apagado_medio:
  [1: fuego_apagado,
   2: sensor(batt, medium),
   3: notin(modo_recarga)]
  ==>
  [eliminate(1),
   insert(modo_recarga)].

rule fuego_apagado_fin:
  [1: fuego_apagado]
  ==>
  [eliminate(1)].

rule volver_bateria_media:
  [1: sensor(batt,medium),
   2: notin(modo_recarga)]
  ==>
  [insert(modo_recarga)].

rule volver_bateria_baja:
  [1: sensor(batt,low),
   2: notin(modo_recarga)]
  ==>
  [insert(modo_recarga)].


/* VUELTA A LA BASE: buscar el camino negro, seguirlo y entrar en la base */

rule buscar_base_E:
  [1: modo_recarga,
   2: sensor(cell, base)]
   ==>
   [eliminate(1)].

rule buscar_base_girar_linea:
  [1: modo_recarga,
   2: cruzando,
   3: sensor(cell, black),
   4: notin(siguiendo_linea)]
   ==>
   [do([turnL]),
    eliminate(2),
    insert(siguiendo_linea)].

rule buscar_base_girar_linea_1:
  [1: modo_recarga,
   2: cruzando,
   3: sensor(cell, black)]
   ==>
   [do([turnL]),
    eliminate(2)].

rule buscar_base_fuego:
  [1: modo_recarga,
   2: siguiendo_linea,
   3: sensor(light, bright)]
   ==>
   [do([put-out])].

rule buscar_base_delante:
  [1: modo_recarga,
   2: siguiendo_linea,
   3: sensor(cell, black),
   4: sensor(light, normal),
   5: sensor(prox, false)]
   ==>
   [do([fwd])].

rule buscar_base_fin_linea:
  [1: modo_recarga,
   2: siguiendo_linea,
   3: sensor(cell,black),
   4: sensor(prox,true)]
  ==>
  [do([turnL,turnL])].

rule buscar_base_seguir:
  [1: modo_recarga,
   2: siguiendo_linea,
   3: sensor(cell,black),
   4: sensor(light,dark),
   5: sensor(prox,false)]
  ==>
  [do([fwd])].


rule buscar_base_entrar_linea:
  [1: modo_recarga,
   2: notin(siguiendo_linea),
   3: sensor(cell, black),
   4: sensor(light, dark),
   5: sensor(prox, false)]
   ==>
   [do([fwd]),
    insert(siguiendo_linea)].

rule buscar_base_1:
  [1: modo_recarga,
   2: sensor(cell, normal),
   3: sensor(light, dark),
   4: sensor(prox, false),
   5: notin(cruzando)]
   ==>
   [do([fwd]),
    insert(cruzando)].

rule buscar_base_3:
  [1: modo_recarga,
   2: sensor(cell, normal),
   3: sensor(light, normal),
   4: sensor(prox, false)]
   ==>
   [do([fwd])].

rule buscar_base_4:
  [1: modo_recarga]
   ==>
   [do([turnL])].

/* FUEGO ENCONTRADO: apagarlo y apuntarlo para decidir si recargar */

rule apagar_fuego:
  [1: sensor(light,bright)]
  ==>
  [do([put-out]),
   insert(fuego_apagado)].

/* PAREDES Y OBSTACULOS: girar ante una pared y rodear obstaculos */

rule pared:
  [1: sensor(prox, true),
   2: sensor(light, dark)]
  ==>
  [do([turnL])].

rule esquiva_objeto_1:
  [1: esquivar,
   2: sensor(prox, true)]
  ==>
  [do([turnL])].

rule esquiva_objeto:
  [1: sensor(prox, true),
   2: sensor(light, normal),
   3: notin(esquivar)]
  ==>
  [do([turnL]),
   insert(esquivar)].

rule esquiva_objeto_2:
  [1: esquivar,
   2: sensor(prox, false),
   3: sensor(light, normal)]
  ==>
  [do([fwd, turnR]),
   eliminate(1)].

rule esquiva_objeto_3:
  [1: esquivar,
   2: sensor(prox, false),
   3: sensor(light, dark)]
  ==>
  [do([fwd, turnR]),
   eliminate(1)].

/* BUSCAR FUEGO: seguir el gradiente de temperatura */

rule buscar_fuego_1:
  [1: sensor(temp,up),
   2: sensor(prox,false),
   3: notin(modo_recarga)]
  ==>
  [do([fwd])].

rule buscar_fuego:
  [1: sensor(temp,down),
   2: notin(modo_recarga)]
  ==>
  [do([turnL,turnL])].

rule buscar_fuego_2:
  [1: sensor(temp,equal),
   2: sensor(cell,base),
   3: sensor(prox,false),
   4: notin(modo_recarga)]
  ==>
  [do([fwd])].

rule buscar_fuego_2b:
  [1: sensor(temp,equal),
   2: sensor(prox,false),
   3: notin(modo_recarga)]
  ==>
  [do([fwd])].

rule buscar_fuego_2c:
  [1: sensor(temp,equal),
   2: sensor(prox,true),
   3: notin(modo_recarga)]
  ==>
  [do([turnL])].

rule buscar_fuego_3:
  [1: sensor(prox,true),
   2: notin(modo_recarga)]
  ==>
  [do([turnL])].
