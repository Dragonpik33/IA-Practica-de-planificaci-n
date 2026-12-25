(define (problem marte-ext3-3-comb-c)
  (:domain marte)
  (:objects
    r1 r2 - rover
    al1 al2 - almacen
    as1 as2 as3 as4 as5 as6 - asentamiento
    per1 per2 per3 per4 - persona
    sum1 sum2 sum3 - suministro
    comida mecanico medico oxigeno - clase
    pet1 pet2 pet3 pet4 pet5 pet6 pet7 pet8 pet9 pet10 - peticion)
  (:init
    ; mapa (caminos en ambos sentidos)
    (camino al1 as4) (camino as4 al1)
    (camino as5 as4) (camino as4 as5)
    (camino as3 as4) (camino as4 as3)
    (camino al2 as3) (camino as3 al2)
    (camino as6 as5) (camino as5 as6)
    (camino as1 al2) (camino al2 as1)
    (camino as2 as1) (camino as1 as2)
    (camino as5 al1) (camino al1 as5)
    (camino as1 as6) (camino as6 as1)
    ; rovers
    (estacionado r1 al1) (= (plazas r1) 2) (= (combustible r1) 11)
    (estacionado r2 as4) (= (plazas r2) 2) (= (combustible r2) 11)
    (activo per1) (siguiente per1 sum1) (siguiente sum1 per2) (siguiente per2 sum2) (siguiente sum2 per3) (siguiente per3 sum3) (siguiente sum3 per4) (siguiente per4 r1) (siguiente r1 r2)
    ; recursos disponibles
    (en per1 as4) (es per1 mecanico) (= (ocupa per1) 1)
    (en sum1 al2) (es sum1 comida) (= (ocupa sum1) 2)
    (en per2 as4) (es per2 medico) (= (ocupa per2) 1)
    (en sum2 al2) (es sum2 oxigeno) (= (ocupa sum2) 2)
    (en per3 as1) (es per3 medico) (= (ocupa per3) 1)
    (en sum3 al2) (es sum3 comida) (= (ocupa sum3) 2)
    (en per4 as4) (es per4 mecanico) (= (ocupa per4) 1)
    ; peticiones
    (pendiente pet1) (pide pet1 mecanico as3) (= (prioridad pet1) 1)
    (pendiente pet2) (pide pet2 comida as1) (= (prioridad pet2) 2)
    (pendiente pet3) (pide pet3 medico as5) (= (prioridad pet3) 2)
    (pendiente pet4) (pide pet4 oxigeno as1) (= (prioridad pet4) 3)
    (pendiente pet5) (pide pet5 medico as1) (= (prioridad pet5) 2)
    (pendiente pet6) (pide pet6 comida as2) (= (prioridad pet6) 3)
    (pendiente pet7) (pide pet7 mecanico as1) (= (prioridad pet7) 2)
    (pendiente pet8) (pide pet8 comida as6) (= (prioridad pet8) 3)
    (pendiente pet9) (pide pet9 mecanico as2) (= (prioridad pet9) 3)
    (pendiente pet10) (pide pet10 comida as2) (= (prioridad pet10) 3)
    (= (combustible-gastado) 0)
    (= (prioridad-perdida) 0)
  )
  (:goal (forall (?c - recurso) (entregado ?c)))
  (:metric minimize (+ (* 1 (prioridad-perdida)) (* 10 (combustible-gastado))))
)
