#!/usr/bin/env python3
"""Compile all declarations and record their kernel axiom dependencies."""
from __future__ import annotations

import argparse
import json
import os
from pathlib import Path
import re
import subprocess
from datetime import datetime, timezone
from corpus import ROOT, load_corpus, claim_digest, digest


def declaration_audit(declaration: str, kind: str) -> list[str]:
    """Check the compiled declaration, including the codomain of predicates."""
    lines = ["run_cmd do", "  let env ← getEnv", f"  match env.find? ``{declaration} with"]
    if kind == "model_theorem":
        lines.append("  | some (.thmInfo _) => pure ()")
    elif kind == "empirical_claim":
        # A definition alone could be a Nat, Bool, or proof object. An empirical
        # statement must instead be Prop, possibly behind arguments and aliases.
        lines += [
            "  | some (.defnInfo info) =>",
            "    liftTermElabM do",
            "      forallTelescopeReducing info.type fun _ codomain => do",
            "        match (← whnf codomain) with",
            "        | .sort .zero => pure ()",
            f'        | _ => throwError "Empirical declaration must return Prop: {declaration}"',
        ]
    else:
        raise ValueError(f"Unexpected claim kind: {kind}")
    lines += [f'  | _ => throwError "Wrong declaration kind: {declaration}"', f"#print axioms {declaration}", ""]
    return lines


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--lake", default=os.environ.get("LAKE", "lake"))
    args = p.parse_args()
    build = ROOT / "build"
    build.mkdir(exist_ok=True)
    # Never leave an earlier successful report after a failed current build.
    report_path = build / "verification.json"
    report_path.unlink(missing_ok=True)
    claims, sources, modules = load_corpus()
    env = os.environ.copy()
    if "/" in args.lake:
        env["PATH"] = str(Path(args.lake).resolve().parent) + os.pathsep + env.get("PATH", "")
    version = subprocess.check_output([args.lake, "env", "lean", "--version"], cwd=ROOT, env=env, text=True).strip()
    if "version 4.19.0," not in version: raise SystemExit(f"Unexpected toolchain: {version}")
    subprocess.run([args.lake, "build"], cwd=ROOT, env=env, check=True)
    audit = ["import BioLean", "import Lean.Elab.Command", "import Lean.Meta", "open Lean Elab Command Meta", ""]
    for c in claims:
        audit += declaration_audit(c["lean_declaration"], c["kind"])
    audit_path = build / "Audit.lean"
    audit_path.write_text("\n".join(audit), encoding="utf-8")
    result = subprocess.run([args.lake, "env", "lean", str(audit_path)], cwd=ROOT, env=env, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    (build / "lean-audit.txt").write_text(result.stdout, encoding="utf-8")
    print(result.stdout)
    if result.returncode: raise SystemExit(result.returncode)
    if "sorryAx" in result.stdout: raise SystemExit("A sorry axiom was detected")
    allowed = {"propext", "Quot.sound", "Classical.choice"}
    entries = {}
    for c in claims:
        decl = c["lean_declaration"]
        match = re.search(r"'" + re.escape(decl) + r"' depends on axioms: \[([^\]]*)\]", result.stdout, re.S)
        no_axioms = f"'{decl}' does not depend on any axioms" in result.stdout
        if not match and not no_axioms: raise SystemExit(f"Missing audit result: {decl}")
        axioms = [s.strip() for s in match[1].split(",") if s.strip()] if match else []
        if set(axioms) - allowed: raise SystemExit(f"Unexpected axioms for {decl}: {axioms}")
        entries[c["id"]] = {"status": "theorem_verified" if c["kind"] == "model_theorem" else "statement_checked", "claim_digest": claim_digest(c, modules[c["lean_module"]], sources), "axioms": axioms}
    report = {"toolchain": version, "checked_at": datetime.now(timezone.utc).isoformat(), "corpus_digest": digest({"claims": claims, "sources": sources, "modules": modules}), "entries": entries, "theorems": sum(c["kind"] == "model_theorem" for c in claims), "empirical_definitions": sum(c["kind"] == "empirical_claim" for c in claims), "audit_passed": True}
    report_path.write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Verified {report['theorems']} theorems and checked {report['empirical_definitions']} empirical definitions.")


if __name__ == "__main__": main()
