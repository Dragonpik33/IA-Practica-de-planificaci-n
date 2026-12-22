;; Extension 2: extension 1 + combustible limitado
;; Los rovers planifican su ruta por turnos: primero toda la de r1, luego la de r2...
;; No se pierden soluciones (los rovers solo comparten recursos y peticiones, nunca se
;; pasan carga) y el planificador no explora el mismo plan con los pasos entremezclados.
(define (domain marte)
  (:requirements :adl :typing :fluents)
  (:types
    rover base recurso clase peticion - object
    asentamiento almacen - base
    persona suministro - recurso
  )
  (:predicates
    (camino ?a ?b - base)                 ; se puede ir directamente de a a b
    (estacionado ?r - rover ?b - base)    ; posicion actual del rover
    (en ?c - recurso ?b - base)           ; recurso esperando en una base
    (cargado ?c - recurso ?r - rover)     ; recurso a bordo del rover
    (es ?c - recurso ?k - clase)          ; clase del recurso (medico, comida...)
    (pide ?p - peticion ?k - clase ?a - asentamiento) ; a pide una unidad de k
    (pendiente ?p - peticion)             ; peticion aun no servida
    (entregado ?c - recurso)              ; recurso ya asignado a una peticion
    (activo ?r - rover)                   ; rover que tiene el turno
    (siguiente ?r ?s - rover); s recibe el turno despues de r
  )
  (:functions
    (plazas ?r - rover)        ; plazas libres del rover (2 = vacio)
    (ocupa ?c - recurso)       ; plazas que ocupa: persona 1, suministro 2
    (combustible ?r - rover)   ; movimientos que le quedan al rover
    (combustible-gastado)      ; total gastado por todos los rovers
  )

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
    :parameters (?r - rover ?c - recurso ?k - clase ?p - peticion ?a - asentamiento)
    :precondition (and (activo ?r) (estacionado ?r ?a) (cargado ?c ?r) (es ?c ?k) (pide ?p ?k ?a) (pendiente ?p))
    :effect (and (not (cargado ?c ?r)) (not (pendiente ?p)) (entregado ?c) (increase (plazas ?r) (ocupa ?c)))
  )

  ; r acaba su ruta, vacio, y cede el turno (no gasta combustible)
  (:action pasar-turno
    :parameters (?r ?s - rover)
    :precondition (and (activo ?r) (siguiente ?r ?s) (>= (plazas ?r) 2))
    :effect (and (not (activo ?r)) (activo ?s))
  )
)
