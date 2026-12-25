#!/usr/bin/env python3
"""Valida planes de FF / Metric-FF ejecutandolos paso a paso, sin usar el planificador.
Uso: python3 valida.py PROBLEMA.pddl TRAZA.txt [PROBLEMA TRAZA ...]
Comprueba: mapa, capacidad, combustible, turnos, asignacion y objetivo, y calcula las metricas."""
import re, sys

def lee(f):
    t = re.sub(r";.*", "", open(f, encoding="utf-8").read()).lower()
    ini = t[t.index("(:init"):t.index("(:goal")]
    hechos = [tuple(x.split()) for x in re.findall(r"\(([a-z][^()=]*)\)", ini)]
    num = {tuple(a.split()): float(v) for a, v in re.findall(r"\(=\s*\(([^()]*)\)\s*([\d.]+)\s*\)", ini)}
    met = re.search(r"\(:metric minimize (.*)\)\s*\)\s*$", t, re.S)
    recursos = set()
    for nombres, tipo in re.findall(r"([\w\s-]+?)\s-\s(\w+)", t[t.index("(:objects")+9:t.index("(:init")]):
        if tipo in ("persona", "suministro"): recursos |= set(nombres.split())
    # quita los fluentes numericos de la lista de hechos
    hechos = {h for h in hechos if h not in num}
    return hechos, num, recursos, (met.group(1).strip() if met else None)

def pasos(f):
    t = open(f, encoding="utf-8", errors="replace").read().lower()
    if "found legal plan" not in t: return None
    return [x.split() for x in re.findall(r"^(?:step)?\s*\d+:\s+(.+?)\s*$", t.split("found legal plan")[1], re.M)]

def evalua(e, num):
    """evalua una expresion prefija de la metrica"""
    tk = re.findall(r"[()]|[^\s()]+", e)
    def ev(i):
        if tk[i] != "(": return float(tk[i]), i + 1
        op, i = tk[i+1], i + 2
        if op not in "+*-/": 
            a = [op]
            while tk[i] != ")": a.append(tk[i]); i += 1
            return num[tuple(a)], i + 1
        v = []
        while tk[i] != ")": x, i = ev(i); v.append(x)
        r = v[0]
        for x in v[1:]: r = r + x if op == "+" else r * x if op == "*" else r - x if op == "-" else r / x
        return r, i + 1
    return ev(0)[0]

def valida(prob, traza):
    s, num, recursos, met = lee(prob); plan = pasos(traza)
    if plan is None: return None, "sin plan"
    turnos, n2, n3 = any(h[0] == "activo" for h in s), ("combustible-gastado",) in num, ("prioridad-perdida",) in num
    cap = any(k[0] == "plazas" for k in num)
    total = {k: v for k, v in num.items() if k[0] == "plazas"}
    mov = 0
    for i, (a, *x) in enumerate(plan):
        def exige(c, msg):
            if not c: raise ValueError(f"paso {i} ({a} {' '.join(x)}): {msg}")
        def tiene(*h): exige(h in s, "falta " + " ".join(h))
        if turnos: tiene("activo", x[0])
        if a == "mover":
            r, o, d = x; tiene("estacionado", r, o); tiene("camino", o, d)
            s.remove(("estacionado", r, o)); s.add(("estacionado", r, d)); mov += 1
            if n2:
                exige(num["combustible", r] >= 1, "sin combustible")
                num["combustible", r] -= 1; num["combustible-gastado",] += 1
        elif a == "cargar":
            r, c, b = x; tiene("estacionado", r, b); tiene("en", c, b)
            s.remove(("en", c, b)); s.add(("cargado", c, r))
            if cap:
                exige(num["plazas", r] >= num["ocupa", c], "sin plazas"); num["plazas", r] -= num["ocupa", c]
                car = [h[1] for h in s if h[0] == "cargado" and h[2] == r]
                ns = sum(q.startswith("sum") for q in car)
                exige((ns == 0 and len(car) <= 2) or len(car) == 1, "carga ilegal segun el enunciado")
        elif a == "asignar":
            c, k, p, d = x[:4]; t = x[-1]
            if turnos: tiene("siguiente", c, t); s.remove(("activo", c)); s.add(("activo", t))
            else: tiene("libre", c); s.remove(("libre", c))
            for h in (("es", c, k), ("pide", p, k, d), ("pendiente", p)): tiene(*h)
            s.remove(("pendiente", p)); s.add(("asignado", c, d))
            num["prioridad-perdida",] += 3 - num["prioridad", p]
        elif a == "entregar":
            r, c = x[:2]; b = x[-1]; tiene("estacionado", r, b); tiene("cargado", c, r)
            if len(x) == 3: tiene("asignado", c, b)
            else:
                k, p = x[2:4]; tiene("es", c, k); tiene("pide", p, k, b); tiene("pendiente", p)
                s.remove(("pendiente", p))
                if n3: num["prioridad-perdida",] += 3 - num["prioridad", p]
            s.remove(("cargado", c, r)); s.add(("entregado", c))
            if cap: num["plazas", r] += num["ocupa", c]
        elif a == "pasar-turno":
            r, t = x; tiene("siguiente", r, t); exige(num["plazas", r] >= 2, "cede el turno cargado")
            s.remove(("activo", r)); s.add(("activo", t))
        else: exige(False, "accion desconocida")
    faltan = [c for c in recursos if ("entregado", c) not in s]
    if faltan: raise ValueError("objetivo incumplido: " + " ".join(faltan))
    d = dict(pasos=len(plan), movimientos=mov)
    if n3: d["prioridad_perdida"] = int(num["prioridad-perdida",])
    if met: d["metrica"] = evalua(met, num)
    return d, "ok"

if __name__ == "__main__":
    mal = 0
    for p, t in zip(sys.argv[1::2], sys.argv[2::2]):
        try: d, e = valida(p, t)
        except ValueError as x: d, e = None, f"PLAN INVALIDO: {x}"
        mal += e != "ok"
        print(f"{t.split('/')[-1]:32}", e, *(f"{k}={v:g}" for k, v in (d or {}).items()))
    sys.exit(mal > 0)
