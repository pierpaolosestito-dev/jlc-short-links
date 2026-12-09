"""alertcheck: schema-driven verification of alert catalogs written in ASP.

Usage: python3 alertcheck.py CATALOG.lp SCHEMA.lp [--per-question] [--json]

The schema declares the flat record predicate and its fields:
    record(patient).                      % record atom: patient(ID, f1, ..., fn)
    field(1, "eta", int). field(2, "sede", cat). field(4, "t2", bool). ...
Field names must match those used in alert_field/2.
"""
import sys, json, time, itertools, os
import clingo
from clingo import ast

HERE = os.path.dirname(os.path.abspath(__file__))
ANALYSIS = open(os.path.join(HERE, "analysis.lp")).read()


def solve_facts(text):
    ctl = clingo.Control(["--warn=none"])
    ctl.add("base", [], text)
    ctl.ground([("base", [])])
    with ctl.solve(yield_=True) as h:
        for m in h:
            return list(m.symbols(atoms=True))
    return []


def load_schema(text):
    atoms = solve_facts(text)
    rec = [a.arguments[0].name for a in atoms if a.name == "record"][0]
    fields = sorted((a.arguments[0].number, a.arguments[1].string, a.arguments[2].name)
                    for a in atoms if a.name == "field")
    return rec, fields  # fields: list of (position, name, type)


def num(t):
    if t.ast_type == ast.ASTType.SymbolicTerm and t.symbol.type == clingo.SymbolType.Number:
        return t.symbol
    if t.ast_type == ast.ASTType.UnaryOperation and t.operator_type == ast.UnaryOperator.Minus:
        n = num(t.argument)
        return None if n is None else clingo.Number(-n.number)
    return None


def const(t):
    n = num(t)
    if n is not None:
        return n
    if t.ast_type == ast.ASTType.SymbolicTerm:
        return t.symbol
    return None


def variables(t, acc):
    if t.ast_type == ast.ASTType.Variable:
        acc.add(t.name)
    for k in ("argument", "left", "right"):
        if hasattr(t, k):
            variables(getattr(t, k), acc)
    if hasattr(t, "arguments"):
        for a in t.arguments:
            variables(a, acc)
    return acc


def syntactic_pass(catalog, rec, fields):
    """Read-sets, constants per field, auxiliary joins, and assumption warnings."""
    pos2name = {p: n for p, n, _ in fields}
    n = len(fields)
    read, consts, joins, warnings = {}, {nm: set() for _, nm, _ in fields}, set(), []

    def on(stm):
        if stm.ast_type != ast.ASTType.Rule:
            return
        h = stm.head
        if h.ast_type != ast.ASTType.Literal or getattr(h.atom, "symbol", None) is None:
            return
        if getattr(h.atom.symbol, "name", None) != "alert":
            return
        code = str(h.atom.symbol.arguments[1]).strip('"')
        rs = read.setdefault(code, set())
        vmap, recs = {}, 0
        for lit in stm.body:
            a = getattr(lit, "atom", None)
            if a is not None and a.ast_type == ast.ASTType.SymbolicAtom and a.symbol.name == rec:
                recs += 1
                args = a.symbol.arguments
                if len(args) != n + 1:
                    warnings.append(f"{code}: record atom with {len(args) - 1} fields")
                    continue
                for i, t in enumerate(args[1:], 1):
                    if t.ast_type == ast.ASTType.Variable:
                        if t.name != "_":
                            rs.add(pos2name[i]); vmap[t.name] = pos2name[i]
                    else:
                        rs.add(pos2name[i])
                        c = const(t)
                        if c is not None:
                            consts[pos2name[i]].add(c)
                        else:
                            warnings.append(f"{code}: non-constant term at field {pos2name[i]}")
            elif lit.ast_type != ast.ASTType.Literal:
                warnings.append(f"{code}: aggregate or conditional literal in body")
        if recs != 1:
            warnings.append(f"{code}: {recs} record atoms in body (record locality)")
        for lit in stm.body:
            a = getattr(lit, "atom", None)
            if a is None:
                continue
            if a.ast_type == ast.ASTType.Comparison:
                terms = [a.term] + [g.term for g in a.guards]
                fv = [t for t in terms if t.ast_type == ast.ASTType.Variable and t.name in vmap]
                others = [t for t in terms if not (t.ast_type == ast.ASTType.Variable and t.name in vmap)]
                if len(fv) > 1:
                    warnings.append(f"{code}: comparison between fields (genericity)")
                for t in others:
                    if variables(t, set()) & set(vmap):
                        warnings.append(f"{code}: arithmetic on a field (genericity)")
                    c = const(t)
                    if c is not None:
                        for v in fv:
                            consts[vmap[v.name]].add(c)
            elif a.ast_type == ast.ASTType.SymbolicAtom and a.symbol.name != rec:
                sym = a.symbol
                if sym.ast_type != ast.ASTType.Function:
                    continue
                for k, t in enumerate(sym.arguments):
                    if t.ast_type == ast.ASTType.Variable and t.name in vmap:
                        joins.add((sym.name, len(sym.arguments), k, vmap[t.name]))
                    elif variables(t, set()) & set(vmap):
                        warnings.append(f"{code}: field inside a compound term (genericity)")

    ast.parse_string(catalog, on)
    # Constants of auxiliary relations at joined positions (their extension is
    # computed from the catalog program alone, i.e., without records).
    if joins:
        ext = solve_facts(catalog)
        for p, ar, k, f in joins:
            for s in ext:
                if s.name == p and len(s.arguments) == ar:
                    consts[f].add(s.arguments[k])
    return read, consts, sorted(set(warnings))


def representatives(fields, consts):
    dom = {}
    for _, f, ty in fields:
        cs = consts[f]
        ints = {c.number for c in cs if c.type == clingo.SymbolType.Number}
        other = {str(c) for c in cs if c.type != clingo.SymbolType.Number}
        vals = {str(i + d) for i in ints for d in (-1, 0, 1)} | other
        if ty == "bool":
            vals |= {"true", "false"}
        elif ty == "cat":
            vals |= {"fresh"}
        elif ty == "int" and not vals:
            vals = {"0"}
        dom[f] = sorted(vals)
    return dom


def generated_program(rec, fields, dom):
    out = [f'field("{f}").' for _, f, _ in fields]
    out += [f'dom("{f}",{v}).' for f in dom for v in dom[f]]
    body = ", ".join(f'val(P,"{f}",V{p})' for p, f, _ in fields)
    head = f"{rec}(P, " + ", ".join(f"V{p}" for p, _, _ in fields) + ")"
    out.append(f"{head} :- vp(P), {body}.")
    return "\n".join(out) + "\n"


def catalog_facts(catalog):
    atoms = solve_facts(catalog + "\n#show alert_rule/1. #show alert_field/2.")
    codes = sorted(a.arguments[0].string for a in atoms if a.name == "alert_rule")
    fields = {c: set() for c in codes}
    for a in atoms:
        if a.name == "alert_field":
            fields.setdefault(a.arguments[0].string, set()).add(a.arguments[1].string)
    return codes, fields


def questions(codes, decl):
    qs = [f'sat("{c}")' for c in codes]
    qs += [f'imp("{a}","{b}")' for a in codes for b in codes if a != b]
    qs += [f'exc("{a}","{b}")' for a, b in itertools.combinations(codes, 2)]
    qs += [f'rel("{c}","{f}")' for c in codes for f in sorted(decl.get(c, ()))]
    return qs


def run(catalog, schema, per_question=False):
    t0 = time.time()
    rec, fields = load_schema(schema)
    read, consts, warnings = syntactic_pass(catalog, rec, fields)
    dom = representatives(fields, consts)
    codes, decl = catalog_facts(catalog)
    base = catalog + "\n" + ANALYSIS + "\n" + generated_program(rec, fields, dom)
    W, stats = set(), {}

    def solve(extra):
        ctl = clingo.Control(["--opt-strategy=usc", "--warn=none"])
        ctl.add("base", [], base + extra)
        t = time.time(); ctl.ground([("base", [])]); tg = time.time() - t
        last = []
        with ctl.solve(yield_=True) as h:
            for m in h:
                last = [str(s.arguments[0]) for s in m.symbols(shown=True)]
        lp = ctl.statistics["problem"]["lp"]
        return last, tg, time.time() - t - tg, int(lp["atoms"]), int(lp["rules"])

    qs = questions(codes, decl)
    if per_question:
        for q in qs:
            W.update(solve(f"ask({q}).\n")[0])
    else:
        last, tg, ts, at, ru = solve("all.\n")
        W.update(last)
        stats.update(ground=tg, solve=ts, atoms=at, rules=ru)
    sat = [c for c in codes if f'sat("{c}")' in W]
    report = {
        "warnings": warnings,
        "undeclared": sorted((c, f) for c in codes for f in read.get(c, set()) - decl.get(c, set())),
        "unsatisfiable": [c for c in codes if c not in sat],
        "entailments": [(a, b) for a in sat for b in codes if a != b and f'imp("{a}","{b}")' not in W],
        "exclusive": [(a, b) for a, b in itertools.combinations(codes, 2) if f'exc("{a}","{b}")' not in W],
        "irrelevant": [(c, f) for c in codes for f in sorted(decl.get(c, ())) if f'rel("{c}","{f}")' not in W],
        "questions": len(qs), "witnesses": len(W),
        "domains": {f: len(v) for f, v in dom.items()},
        "time": time.time() - t0, **stats,
    }
    return report, dom


if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    rep, dom = run(open(args[0]).read(), open(args[1]).read(), "--per-question" in sys.argv)
    if "--json" in sys.argv:
        print(json.dumps(rep, indent=1))
    else:
        for k, v in rep.items():
            print(f"{k}: {v}")
