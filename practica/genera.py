#!/usr/bin/env python3
"""Genera los problemas PDDL de los cuatro niveles a partir de un mismo escenario.
Uso:  python3 genera.py                      -> regenera los escenarios 1 y 2
      python3 genera.py SEMILLA BASES ROVERS RECURSOS NOMBRE -> escenario aleatorio"""
import random, sys, os
AQUI = os.path.dirname(os.path.abspath(__file__))
PERSONAL, SUMIN = ["medico", "mecanico"], ["oxigeno", "comida"]

# Escenario 1: disenado a mano (mapa dibujable, 2 rovers, 6 recursos, 10 peticiones)
ESC1 = dict(
    almacenes=["al1", "al2"], asentamientos=["as1", "as2", "as3", "as4"],
    caminos=[("al1","as1"),("as1","as2"),("as2","al2"),("as2","as3"),("as3","as4"),("al2","as4")],
    rovers={"r1": ("as1", 8), "r2": ("as4", 8)},
    recursos={"sum1":("oxigeno","al1"), "sum2":("comida","al1"), "sum3":("comida","al2"),
              "per1":("medico","as1"), "per2":("medico","as3"), "per3":("mecanico","as3")},
    # peticion: (clase, asentamiento, prioridad)
    peticiones={"pet1":("oxigeno","as1",1), "pet2":("oxigeno","as4",3),
                "pet3":("comida","as2",2), "pet4":("comida","as1",1), "pet5":("comida","as3",3),
                "pet6":("medico","as2",1), "pet7":("medico","as4",2), "pet8":("medico","as1",3),
                "pet9":("mecanico","as2",2), "pet10":("mecanico","as4",1)})

def aleatorio(semilla, nb, nr, nc):
    rnd = random.Random(semilla)
    na = max(1, nb // 3)
    alm = [f"al{i+1}" for i in range(na)]; ase = [f"as{i+1}" for i in range(nb - na)]
    b = alm + ase; rnd.shuffle(b)
    # arbol de expansion (conexo) + unos pocos caminos extra (no completo)
    cam = [(b[i], b[rnd.randrange(max(0, i-3), i)]) for i in range(1, nb)]
    falta = [(x, y) for i, x in enumerate(b) for y in b[:i] if (x, y) not in cam]
    cam += rnd.sample(falta, min(len(falta), nb // 4))
    rec, pet = {}, {}
    for i in range(nc):
        if i % 2: rec[f"sum{i//2+1}"] = (rnd.choice(SUMIN), rnd.choice(alm))
        else:     rec[f"per{i//2+1}"] = (rnd.choice(PERSONAL), rnd.choice(ase))
    # por cada clase, al menos tantas peticiones como recursos (y alguna mas)
    clases = [k for k, _ in rec.values()]
    clases += [rnd.choice(clases) for _ in range(max(1, nc // 2))]
    for i, k in enumerate(clases):
        pet[f"pet{i+1}"] = (k, rnd.choice(ase), rnd.randint(1, 3))
    return dict(almacenes=alm, asentamientos=ase, caminos=cam,
                rovers={f"r{i+1}": (rnd.choice(b), nb + 3) for i in range(nr)},
                recursos=rec, peticiones=pet)

def pddl(e, nivel, nombre, metrica=None):
    per = [r for r in e["recursos"] if r.startswith("per")]
    sumi = [r for r in e["recursos"] if r.startswith("sum")]
    clases = sorted({k for k, *_ in e["peticiones"].values()})
    o = [f"(define (problem {nombre})", "  (:domain marte)", "  (:objects",
         f"    {' '.join(e['rovers'])} - rover", f"    {' '.join(e['almacenes'])} - almacen",
         f"    {' '.join(e['asentamientos'])} - asentamiento"]
    if per:  o.append(f"    {' '.join(per)} - persona")
    if sumi: o.append(f"    {' '.join(sumi)} - suministro")
    o += [f"    {' '.join(clases)} - clase", f"    {' '.join(e['peticiones'])} - peticion)", "  (:init",
          "    ; mapa (caminos en ambos sentidos)"]
    o += [f"    (camino {a} {b}) (camino {b} {a})" for a, b in e["caminos"]]
    o.append("    ; rovers")
    for r, (b, f) in e["rovers"].items():
        s = f"    (estacionado {r} {b})"
        if nivel >= 1: s += f" (= (plazas {r}) 2)"
        if nivel >= 2: s += f" (= (combustible {r}) {f})"
        o.append(s)
    if nivel >= 2: # turnos: r1 -> r2 -> ... (en la ext3, antes eligen peticion los recursos)
        rs = (list(e["recursos"]) if nivel >= 3 else []) + list(e["rovers"])
        o.append("    " + " ".join([f"(activo {rs[0]})"] + [f"(siguiente {a} {b})" for a, b in zip(rs, rs[1:])]))
    o.append("    ; recursos disponibles")
    for c, (k, b) in e["recursos"].items():
        s = f"    (en {c} {b}) (es {c} {k})"
        if nivel >= 1: s += f" (= (ocupa {c}) {1 if c in per else 2})"
        o.append(s)
    o.append("    ; peticiones")
    for p, (k, a, pr) in e["peticiones"].items():
        s = f"    (pendiente {p}) (pide {p} {k} {a})"
        if nivel >= 3: s += f" (= (prioridad {p}) {pr})"
        o.append(s)
    if nivel >= 2: o.append("    (= (combustible-gastado) 0)")
    if nivel >= 3: o.append("    (= (prioridad-perdida) 0)")
    o += ["  )", "  (:goal (forall (?c - recurso) (entregado ?c)))"]
    if metrica: o.append(f"  (:metric minimize {metrica})")
    return "\n".join(o) + "\n)\n"

G, P = "(combustible-gastado)", "(prioridad-perdida)"
def comb(wp, wg): return f"(+ (* {wp} {P}) (* {wg} {G}))"
def escribe(e, n):
    def w(d, f, *a):
        os.makedirs(f"{AQUI}/{d}", exist_ok=True)
        open(f"{AQUI}/{d}/{f}.pddl", "w").write(pddl(e, *a))
    w("basico", f"problema{n}", 0, f"marte-basico-{n}")
    w("ext1", f"problema{n}", 1, f"marte-ext1-{n}")
    w("ext2", f"problema{n}", 2, f"marte-ext2-{n}")
    w("ext2", f"problema{n}-min", 2, f"marte-ext2-{n}-min", G)
    w("ext3", f"problema{n}-prio", 3, f"marte-ext3-{n}-prio", P)
    w("ext3", f"problema{n}-comb-p", 3, f"marte-ext3-{n}-comb-p", comb(10, 1))
    w("ext3", f"problema{n}-comb-c", 3, f"marte-ext3-{n}-comb-c", comb(1, 10))

if __name__ == "__main__":
    if len(sys.argv) == 6:
        s, nb, nr, nc = map(int, sys.argv[1:5]); escribe(aleatorio(s, nb, nr, nc), sys.argv[5])
    else:
        escribe(ESC1, "1"); escribe(aleatorio(7, 9, 3, 8), "2")
