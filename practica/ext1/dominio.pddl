;; Extension 1: maximo 2 personas o 1 suministro por rover
(define (domain marte)
  (:requirements :adl :typing :fluents)
  (:types
    rover base recurso clase peticion - object
    asentamiento almacen - base
    persona suministro - recurso)
  (:predicates
    (camino ?a ?b - base)                 ; se puede ir directamente de a a b
    (estacionado ?r - rover ?b - base)    ; posicion actual del rover
    (en ?c - recurso ?b - base)           ; recurso esperando en una base
    (cargado ?c - recurso ?r - rover)     ; recurso a bordo del rover
    (es ?c - recurso ?k - clase)          ; clase del recurso (medico, comida...)
    (pide ?p - peticion ?k - clase ?a - asentamiento) ; a pide una unidad de k
    (pendiente ?p - peticion)             ; peticion aun no servida
    (entregado ?c - recurso))             ; recurso ya asignado a una peticion
  (:functions
    (plazas ?r - rover)        ; plazas libres del rover (2 = vacio)
    (ocupa ?c - recurso)       ; plazas que ocupa: persona 1, suministro 2
  )

  (:action mover
    :parameters (?r - rover ?a ?b - base)
    :precondition (and (estacionado ?r ?a) (camino ?a ?b))
    :effect (and (not (estacionado ?r ?a)) (estacionado ?r ?b)))

  (:action cargar
    :parameters (?r - rover ?c - recurso ?b - base)
    :precondition (and (estacionado ?r ?b) (en ?c ?b) (>= (plazas ?r) (ocupa ?c)))
    :effect (and (not (en ?c ?b)) (cargado ?c ?r) (decrease (plazas ?r) (ocupa ?c))))

  (:action entregar
    :parameters (?r - rover ?c - recurso ?k - clase ?p - peticion ?a - asentamiento)
    :precondition (and (estacionado ?r ?a) (cargado ?c ?r) (es ?c ?k)
                       (pide ?p ?k ?a) (pendiente ?p))
    :effect (and (not (cargado ?c ?r)) (not (pendiente ?p)) (entregado ?c)
                 (increase (plazas ?r) (ocupa ?c))))
)
