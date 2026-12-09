#!/usr/bin/env python3
"""Build the complete static site. A current Lean audit is required by default."""
from __future__ import annotations
import argparse
import json
import os
import re
import shutil
from datetime import datetime, timezone
from corpus import ROOT, load_corpus, read_json, digest, claim_digest, extract_block, classify_reviews
from package_source import package_source


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--allow-unverified", action="store_true", help="Development only; badges remain unverified")
    p.add_argument("--repository", default=os.environ.get("GITHUB_REPOSITORY"))
    p.add_argument("--reviews", default=str(ROOT / "data/reviews.json"))
    args = p.parse_args()
    claims, sources, modules = load_corpus()
    config = read_json(ROOT / "data/config.json")
    if args.repository: config["repository"] = args.repository
    if config["repository"] and not re.fullmatch(r"[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+", config["repository"]):
        raise SystemExit("Invalid repository")
    corpus_hash = digest({"claims": claims, "sources": sources, "modules": modules})
    verification = read_json(ROOT / "build/verification.json") if (ROOT / "build/verification.json").exists() else None
    valid_report = bool(verification and verification.get("audit_passed") and verification.get("corpus_digest") == corpus_hash)
    if not valid_report and not args.allow_unverified:
        raise SystemExit("No current successful Lean verification; run python3 scripts/verify.py first.")
    if not valid_report: verification = {"audit_passed": False, "entries": {}, "checked_at": None, "toolchain": "Not checked"}
    current, stale = classify_reviews(read_json(__import__('pathlib').Path(args.reviews)), claims, modules, sources)
    enriched = []
    for c in claims:
        row = dict(c)
        row["claim_digest"] = claim_digest(c, modules[c["lean_module"]], sources)
        row["lean_code"] = extract_block(modules[c["lean_module"]], c["id"])
        row["verification"] = verification["entries"].get(c["id"], {"status": "unverified", "axioms": []})
        row["reviews"] = [r for r in current if r["claim_id"] == c["id"]]
        row["stale_reviews"] = [r for r in stale if r["claim_id"] == c["id"]]
        row["review_status"] = "has_reviews" if row["reviews"] else "unreviewed"
        enriched.append(row)
    dist = ROOT / "dist"
    dist.mkdir(exist_ok=True)
    for path in (ROOT / "web").iterdir():
        if path.is_file(): shutil.copy2(path, dist / path.name)
    data = {"schema_version": 1, "config": config, "built_at": datetime.now(timezone.utc).isoformat(), "corpus_digest": corpus_hash, "verification": {k: v for k, v in verification.items() if k != "entries"}, "claims": enriched, "sources": sources, "modules": modules, "review_policy": "Independent opinions, not a vote establishing biological truth. Most recently created current-version review issue per GitHub author is counted; obsolete versions remain visible. Source bibliographic records and module definitions are included in each claim digest."}
    (dist / "data.json").write_text(json.dumps(data, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    (dist / ".nojekyll").touch()
    (dist / "lean").mkdir(exist_ok=True)
    for name, source in modules.items():
        (dist / "lean" / (name.split(".")[-1] + ".lean")).write_text(source, encoding="utf-8")
    if valid_report:
        shutil.copy2(ROOT / "build/lean-audit.txt", dist / "lean-audit.txt")
        shutil.copy2(ROOT / "build/verification.json", dist / "verification.json")
    else:
        (dist / "lean-audit.txt").unlink(missing_ok=True)
        (dist / "verification.json").unlink(missing_ok=True)
    package_source()
    print(json.dumps({"claims": len(claims), "sources": len(sources), "verified": valid_report, "reviews": len(current), "stale_reviews": len(stale), "repository": config["repository"], "output": str(dist)}, ensure_ascii=False))


if __name__ == "__main__": main()
