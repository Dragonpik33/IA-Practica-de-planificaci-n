(define (problem marte-ext3-1-comb-p)
  (:domain marte)
  (:objects
    r1 r2 - rover
    al1 al2 - almacen
    as1 as2 as3 as4 - asentamiento
    per1 per2 per3 - persona
    sum1 sum2 sum3 - suministro
    comida mecanico medico oxigeno - clase
    pet1 pet2 pet3 pet4 pet5 pet6 pet7 pet8 pet9 pet10 - peticion
  )
  (:init
    ; mapa (caminos en ambos sentidos)
    (camino al1 as1) (camino as1 al1)
    (camino as1 as2) (camino as2 as1)
    (camino as2 al2) (camino al2 as2)
    (camino as2 as3) (camino as3 as2)
    (camino as3 as4) (camino as4 as3)
    (camino al2 as4) (camino as4 al2)
    
    ; rovers
    (estacionado r1 as1) (= (plazas r1) 2) (= (combustible r1) 8)
    (estacionado r2 as4) (= (plazas r2) 2) (= (combustible r2) 8)
    (activo sum1) (siguiente sum1 sum2) (siguiente sum2 sum3) (siguiente sum3 per1) (siguiente per1 per2) (siguiente per2 per3) (siguiente per3 r1) (siguiente r1 r2)
    
    ; recursos disponibles
    (en sum1 al1) (es sum1 oxigeno) (= (ocupa sum1) 2)
    (en sum2 al1) (es sum2 comida) (= (ocupa sum2) 2)
    (en sum3 al2) (es sum3 comida) (= (ocupa sum3) 2)
    (en per1 as1) (es per1 medico) (= (ocupa per1) 1)
    (en per2 as3) (es per2 medico) (= (ocupa per2) 1)
    (en per3 as3) (es per3 mecanico) (= (ocupa per3) 1)
    
    ; peticiones
    (pendiente pet1) (pide pet1 oxigeno as1) (= (prioridad pet1) 1)
    (pendiente pet2) (pide pet2 oxigeno as4) (= (prioridad pet2) 3)
    (pendiente pet3) (pide pet3 comida as2) (= (prioridad pet3) 2)
    (pendiente pet4) (pide pet4 comida as1) (= (prioridad pet4) 1)
    (pendiente pet5) (pide pet5 comida as3) (= (prioridad pet5) 3)
    (pendiente pet6) (pide pet6 medico as2) (= (prioridad pet6) 1)
    (pendiente pet7) (pide pet7 medico as4) (= (prioridad pet7) 2)
    (pendiente pet8) (pide pet8 medico as1) (= (prioridad pet8) 3)
    (pendiente pet9) (pide pet9 mecanico as2) (= (prioridad pet9) 2)
    (pendiente pet10) (pide pet10 mecanico as4) (= (prioridad pet10) 1)
    (= (combustible-gastado) 0)
    (= (prioridad-perdida) 0)
  )
  (:goal (forall (?c - recurso) (entregado ?c)))
  (:metric minimize (+ (* 10 (prioridad-perdida)) (* 1 (combustible-gastado))))
)
