"""Shared, dependency-free corpus validation. No network or subprocess side effects."""
from __future__ import annotations

import hashlib
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DOMAINS = {"genetics": "Genetics", "population": "Population", "neuroscience": "Neuroscience"}
KINDS = {"model_theorem", "empirical_claim"}
ALLOWED_IMPORTS = {"Std", "Std.Internal.Rat"}
CHOICES = {"yes", "no", "uncertain", "not_applicable"}
REVIEW_FIELDS = ("semantic_fidelity", "assumptions_complete", "source_support", "biological_scope")


def read_json(path: Path):
    return json.loads(path.read_text(encoding="utf-8"))


def digest(value) -> str:
    raw = json.dumps(value, ensure_ascii=False, sort_keys=True, separators=(",", ":"))
    return hashlib.sha256(raw.encode("utf-8")).hexdigest()


def strip_lean_comments(text: str) -> str:
    # Nested Lean block comments and line comments; preserve strings for scanner.
    out, i, depth, quoted = [], 0, 0, False
    while i < len(text):
        pair = text[i:i + 2]
        if depth:
            if pair == "/-":
                depth += 1; i += 2
            elif pair == "-/":
                depth -= 1; i += 2
            else:
                if text[i] == "\n": out.append("\n")
                i += 1
        elif not quoted and pair == "/-":
            # A comment separates tokens: import/- comment -/Local must not
            # become importLocal and evade the import policy below.
            out.append(" "); depth = 1; i += 2
        elif not quoted and pair == "--":
            end = text.find("\n", i)
            i = len(text) if end < 0 else end
        elif text[i] == '"':
            quoted = not quoted; out.append(text[i]); i += 1
        elif quoted and text[i] == "\\":
            out.append(text[i:i + 2]); i += 2
        else:
            out.append(text[i]); i += 1
    if depth: raise ValueError("Unterminated Lean block comment")
    return "".join(out)


def validate_imports(module: str, code: str) -> None:
    """Keep every biological definition inside its hashed domain source.

    The corpus uses canonical, one-import-per-line headers. Only these pinned
    toolchain modules are allowed; local helpers would require dependency hashes.
    """
    imports, header = [], True
    for line in code.splitlines():
        stripped = line.strip()
        if not stripped:
            continue
        if re.match(r"import\b", stripped):
            match = re.fullmatch(r"import[ \t]+([A-Za-z][A-Za-z0-9_.]*)", stripped)
            if not header or not match or match[1] not in ALLOWED_IMPORTS:
                raise ValueError(f"{module}: imports must be Std or Std.Internal.Rat, one per header line")
            imports.append(match[1])
        else:
            header = False
    if not imports:
        raise ValueError(f"{module}: missing an allowed Std import header")


def extract_block(text: str, claim_id: str) -> str:
    start = f"-- CLAIM: {claim_id}"
    end = f"-- END CLAIM: {claim_id}"
    if text.count(start + "\n") != 1 or text.count(end) != 1:
        raise ValueError(f"{claim_id}: requires one matching Lean claim block")
    return text.split(start + "\n", 1)[1].split(end, 1)[0].strip()


def claim_digest(claim: dict, module_source: str, sources: list) -> str:
    # Definitions and referenced bibliographic records both affect review validity.
    refs = {ref["id"] for ref in claim["source_refs"]}
    relevant = sorted((s for s in sources if s["id"] in refs), key=lambda s: s["id"])
    return digest({"claim": claim, "module": module_source, "sources": relevant})


def validate_claims(claims: list, sources: list, modules: dict) -> None:
    ids, declarations = set(), set()
    source_ids = {s["id"] for s in sources}
    if len(source_ids) != len(sources): raise ValueError("Duplicate source ID")
    for source in sources:
        for field in ("id", "title", "url", "year", "kind", "accessed"):
            if not source.get(field): raise ValueError(f"Source {source.get('id')}: missing {field}")
        if not re.match(r"https://[^\s]+$", source["url"]):
            raise ValueError(f"{source['id']}: source must use HTTPS")
    for claim in claims:
        cid = claim.get("id", "")
        if not re.fullmatch(r"(?:GEN|POP|NEU)-\d{3}", cid): raise ValueError(f"Invalid claim ID: {cid}")
        if cid in ids: raise ValueError(f"Duplicate claim ID: {cid}")
        ids.add(cid)
        required = ("title", "statement", "explanation", "domain", "kind", "lean_declaration", "lean_module", "evidence_status")
        for field in required:
            if not isinstance(claim.get(field), str) or not claim[field].strip():
                raise ValueError(f"{cid}: missing {field}")
        for field in ("assumptions", "limitations", "tags", "source_refs"):
            if not isinstance(claim.get(field), list) or not claim[field]:
                raise ValueError(f"{cid}: missing nonempty {field}")
        if claim["domain"] not in DOMAINS or claim["kind"] not in KINDS:
            raise ValueError(f"{cid}: invalid domain or kind")
        expected_module = "BioLean." + DOMAINS[claim["domain"]]
        if claim["lean_module"] != expected_module: raise ValueError(f"{cid}: module mismatch")
        declaration = claim["lean_declaration"]
        if not re.fullmatch(re.escape(expected_module) + r"\.[A-Za-z][A-Za-z0-9_']*", declaration):
            raise ValueError(f"{cid}: unsafe or unexpected declaration name")
        if declaration in declarations: raise ValueError(f"Duplicate declaration {declaration}")
        declarations.add(declaration)
        if claim.get("review_status", "unreviewed") != "unreviewed":
            raise ValueError(f"{cid}: human reviews must not be preassigned")
        expected_evidence = "model_only" if claim["kind"] == "model_theorem" else "source_linked_unreviewed"
        if claim["evidence_status"] != expected_evidence: raise ValueError(f"{cid}: evidence status mismatch")
        for ref in claim["source_refs"]:
            if ref.get("id") not in source_ids: raise ValueError(f"{cid}: unknown source {ref.get('id')}")
            for field in ("locator", "role", "note"):
                if not ref.get(field): raise ValueError(f"{cid}: missing source {field}")
        block = extract_block(modules[expected_module], cid)
        short_name = declaration.split(".")[-1]
        decl_kind = "theorem" if claim["kind"] == "model_theorem" else "def"
        if not re.search(r"\b" + decl_kind + r"\s+" + re.escape(short_name) + r"\b", strip_lean_comments(block)):
            raise ValueError(f"{cid}: expected {decl_kind} {short_name}")
    for name, text in modules.items():
        code = strip_lean_comments(text)
        validate_imports(name, code)
        banned = re.search(r"\b(sorry|admit|axiom|unsafe|native_decide|implemented_by)\b", code)
        if banned: raise ValueError(f"{name}: forbidden token {banned.group()}")
        marked = set(re.findall(r"^-- CLAIM: ((?:GEN|POP|NEU)-\d{3})$", text, flags=re.M))
        metadata = {c["id"] for c in claims if c["lean_module"] == name}
        if marked != metadata: raise ValueError(f"{name}: Lean and JSON IDs differ")


def load_corpus(root: Path = ROOT):
    claims, sources, modules = [], [], {}
    for domain, module in DOMAINS.items():
        claims.extend(read_json(root / "data" / "claims" / f"{domain}.json"))
        sources.extend(read_json(root / "data" / "sources" / f"{domain}.json"))
        modules["BioLean." + module] = (root / "BioLean" / f"{module}.lean").read_text(encoding="utf-8")
    claims.sort(key=lambda c: c["id"])
    validate_claims(claims, sources, modules)
    return claims, sources, modules


def classify_reviews(reviews: list, claims: list, modules: dict, sources: list):
    hashes = {c["id"]: claim_digest(c, modules[c["lean_module"]], sources) for c in claims}
    current, stale = [], []
    latest = {}
    for review in reviews:
        if review.get("claim_id") not in hashes: continue
        if any(review.get(f) not in CHOICES for f in REVIEW_FIELDS): continue
        if not review.get("reviewer") or not review.get("url"): continue
        row = dict(review)
        row["stale"] = row.get("claim_digest") != hashes[row["claim_id"]]
        if row["stale"]:
            stale.append(row)
        else:
            key = (row["claim_id"], row["reviewer"])
            previous = latest.get(key)
            if previous is None or (row.get("created_at", ""), row.get("issue_number", 0)) > (previous.get("created_at", ""), previous.get("issue_number", 0)):
                latest[key] = row
    current.extend(latest.values())
    return current, stale
