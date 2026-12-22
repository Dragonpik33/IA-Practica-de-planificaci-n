(define (problem marte-ext3-2-comb-p)
  (:domain marte)
  (:objects
    r1 r2 r3 - rover
    al1 al2 al3 - almacen
    as1 as2 as3 as4 as5 as6 - asentamiento
    per1 per2 per3 per4 - persona
    sum1 sum2 sum3 sum4 - suministro
    comida mecanico medico oxigeno - clase
    pet1 pet2 pet3 pet4 pet5 pet6 pet7 pet8 pet9 pet10 pet11 pet12 - peticion
  )
  (:init
    ; mapa (caminos en ambos sentidos)
    (camino as4 al2) (camino al2 as4)
    (camino as5 al2) (camino al2 as5)
    (camino as2 as5) (camino as5 as2)
    (camino al1 as4) (camino as4 al1)
    (camino as6 as5) (camino as5 as6)
    (camino as1 as2) (camino as2 as1)
    (camino al3 as6) (camino as6 al3)
    (camino as3 as1) (camino as1 as3)
    (camino as2 as4) (camino as4 as2)
    (camino as6 as4) (camino as4 as6)
    
    ; rovers
    (estacionado r1 as5) (= (plazas r1) 2) (= (combustible r1) 12)
    (estacionado r2 as2) (= (plazas r2) 2) (= (combustible r2) 12)
    (estacionado r3 as4) (= (plazas r3) 2) (= (combustible r3) 12)
    (activo per1) (siguiente per1 sum1) (siguiente sum1 per2) (siguiente per2 sum2) (siguiente sum2 per3) (siguiente per3 sum3) (siguiente sum3 per4) (siguiente per4 sum4) (siguiente sum4 r1) (siguiente r1 r2) (siguiente r2 r3)
    
    ; recursos disponibles
    (en per1 as5) (es per1 medico) (= (ocupa per1) 1)
    (en sum1 al1) (es sum1 comida) (= (ocupa sum1) 2)
    (en per2 as2) (es per2 medico) (= (ocupa per2) 1)
    (en sum2 al3) (es sum2 oxigeno) (= (ocupa sum2) 2)
    (en per3 as1) (es per3 mecanico) (= (ocupa per3) 1)
    (en sum3 al1) (es sum3 oxigeno) (= (ocupa sum3) 2)
    (en per4 as3) (es per4 medico) (= (ocupa per4) 1)
    (en sum4 al1) (es sum4 comida) (= (ocupa sum4) 2)
    
    ; peticiones
    (pendiente pet1) (pide pet1 medico as5) (= (prioridad pet1) 3)
    (pendiente pet2) (pide pet2 comida as6) (= (prioridad pet2) 1)
    (pendiente pet3) (pide pet3 medico as3) (= (prioridad pet3) 1)
    (pendiente pet4) (pide pet4 oxigeno as5) (= (prioridad pet4) 3)
    (pendiente pet5) (pide pet5 mecanico as1) (= (prioridad pet5) 3)
    (pendiente pet6) (pide pet6 oxigeno as1) (= (prioridad pet6) 3)
    (pendiente pet7) (pide pet7 medico as2) (= (prioridad pet7) 2)
    (pendiente pet8) (pide pet8 comida as6) (= (prioridad pet8) 3)
    (pendiente pet9) (pide pet9 comida as4) (= (prioridad pet9) 2)
    (pendiente pet10) (pide pet10 mecanico as4) (= (prioridad pet10) 3)
    (pendiente pet11) (pide pet11 medico as4) (= (prioridad pet11) 2)
    (pendiente pet12) (pide pet12 comida as3) (= (prioridad pet12) 1)
    (= (combustible-gastado) 0)
    (= (prioridad-perdida) 0)
  )
  (:goal (forall (?c - recurso) (entregado ?c)))
  (:metric minimize (+ (* 10 (prioridad-perdida)) (* 1 (combustible-gastado))))
)
