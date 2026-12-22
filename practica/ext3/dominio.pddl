;; Extension 3: extension 2 + prioridades
;; Fase 1: cada recurso, por turnos, elige la peticion que servira (aqui se decide la prioridad).
;; Fase 2: los rovers, por turnos, hacen las rutas (aqui se decide el combustible).
;; No se pierden soluciones: todo plan se puede reordenar asi, porque los rovers nunca se pasan carga.
(define (domain marte)
  (:requirements :adl :typing :fluents)
  (:types
    base clase peticion turno - object
    rover recurso - turno ; lo que puede tener el turno
    asentamiento almacen - base
    persona suministro - recurso
  )
  (:predicates
    (camino ?a ?b - base) ; se puede ir directamente de a a b
    (estacionado ?r - rover ?b - base) ; posicion actual del rover
    (en ?c - recurso ?b - base) ; recurso esperando en una base
    (cargado ?c - recurso ?r - rover) ; recurso a bordo del rover
    (es ?c - recurso ?k - clase) ; clase del recurso (medico, comida...)
    (pide ?p - peticion ?k - clase ?a - asentamiento) ; a pide una unidad de k
    (pendiente ?p - peticion) ; peticion aun sin recurso asignado
    (asignado ?c - recurso ?a - asentamiento) ; destino elegido para el recurso
    (entregado ?c - recurso) ; recurso ya entregado en su destino
    (activo ?t - turno) ; recurso o rover que tiene el turno
    (siguiente ?t ?s - turno) ; s recibe el turno despues de t
    )
  (:functions
    (plazas ?r - rover) ; plazas libres del rover (2 = vacio)
    (ocupa ?c - recurso) ; plazas que ocupa: persona 1, suministro 2
    (combustible ?r - rover) ; movimientos que le quedan al rover
    (combustible-gastado) ; total gastado por todos los rovers
    (prioridad ?p - peticion) ; 1, 2 o 3 (3 = maxima)
    (prioridad-perdida) ; suma de (3 - prioridad) de lo asignado
  )

  ; fase 1: el recurso c queda reservado para la peticion p y cede el turno a s
  (:action asignar
    :parameters (?c - recurso ?k - clase ?p - peticion ?a - asentamiento ?s - turno)
    :precondition (and (activo ?c) (siguiente ?c ?s) (es ?c ?k) (pide ?p ?k ?a) (pendiente ?p))
    :effect (and (not (activo ?c)) (activo ?s) (not (pendiente ?p)) (asignado ?c ?a) (increase (prioridad-perdida) (- 3 (prioridad ?p))))
  )

  ; fase 2: rutas de los rovers
  (:action mover
    :parameters (?r - rover ?a ?b - base)
    :precondition (and (activo ?r) (estacionado ?r ?a) (camino ?a ?b) (>= (combustible ?r) 1))
    :effect (and (not (estacionado ?r ?a)) (estacionado ?r ?b) (decrease (combustible ?r) 1) (increase (combustible-gastado) 1))
  )

  (:action cargar
    :parameters (?r - rover ?c - recurso ?b - base)
    :precondition (and (activo ?r) (estacionado ?r ?b) (en ?c ?b) (>= (plazas ?r) (ocupa ?c)))
    :effect (and (not (en ?c ?b)) (cargado ?c ?r) (decrease (plazas ?r) (ocupa ?c)))
  )

  (:action entregar
    :parameters (?r - rover ?c - recurso ?a - asentamiento)
    :precondition (and (activo ?r) (estacionado ?r ?a) (cargado ?c ?r) (asignado ?c ?a))
    :effect (and (not (cargado ?c ?r)) (entregado ?c) (increase (plazas ?r) (ocupa ?c)))
  )

  ; r acaba su ruta, vacio, y cede el turno (no gasta combustible)
  (:action pasar-turno
    :parameters (?r ?s - rover)
    :precondition (and (activo ?r) (siguiente ?r ?s) (>= (plazas ?r) 2))
    :effect (and (not (activo ?r)) (activo ?s))
  )
)
