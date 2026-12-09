#!/usr/bin/env python3
"""Read GitHub issues into a build artifact. Never execute issue content or write to GitHub."""
from __future__ import annotations

import argparse
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import re
import sys
import urllib.request
from corpus import ROOT, REVIEW_FIELDS, CHOICES, load_corpus

MARKER = "<!-- biolean-review:v1 -->"
FORM_HEADINGS = {"claim_id": "Claim ID", "claim_digest": "Claim revision SHA-256", "semantic_fidelity": "Semantic fidelity", "assumptions_complete": "Assumptions complete", "source_support": "Source support", "biological_scope": "Biological scope", "comment": "Reasoning and proposed changes"}


def parse_annotation(body: str) -> dict | None:
    if not isinstance(body, str) or len(body) > 60000: return None
    if MARKER not in body and not re.search(r"^### Review schema\n+biolean-review:v1\s*(?:\n|$)", body, flags=re.M): return None
    blocks = re.findall(r"```json\s*\n(.*?)\n```", body, flags=re.S)
    if blocks:
        if len(blocks) != 1: return None
        try: data = json.loads(blocks[0])
        except (ValueError, TypeError): return None
        if not isinstance(data, dict): return None
    else:
        headings = dict(re.findall(r"^### ([^\n]+)\n+([\s\S]*?)(?=^### |\Z)", body, flags=re.M))
        data = {key: headings.get(title, "").strip() for key, title in FORM_HEADINGS.items()}
        for key in REVIEW_FIELDS:
            data[key] = data[key].split(" — ", 1)[0]
    cid, revision = data.get("claim_id", ""), data.get("claim_digest", "")
    if not isinstance(cid, str) or not re.fullmatch(r"(?:GEN|POP|NEU)-\d{3}", cid): return None
    if not isinstance(revision, str) or not re.fullmatch(r"[a-f0-9]{64}", revision): return None
    if any(data.get(field) not in CHOICES for field in REVIEW_FIELDS): return None
    comment = data.get("comment", "")
    if not isinstance(comment, str) or not comment.strip() or len(comment) > 8000: return None
    return {"claim_id": cid, "claim_digest": revision, **{f: data[f] for f in REVIEW_FIELDS}, "comment": comment.strip(), "schema_version": 1}


def fetch_issues(repository: str, token: str):
    if not re.fullmatch(r"[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+", repository): raise ValueError("Invalid repository")
    results = []
    for page in range(1, 101):
        url = f"https://api.github.com/repos/{repository}/issues?state=all&per_page=100&page={page}"
        headers = {"Accept": "application/vnd.github+json", "X-GitHub-Api-Version": "2022-11-28", "User-Agent": "biolean-review-static-builder"}
        if token: headers["Authorization"] = f"Bearer {token}"
        with urllib.request.urlopen(urllib.request.Request(url, headers=headers), timeout=30) as response:
            batch = json.load(response)
        if not isinstance(batch, list): raise ValueError("Unexpected GitHub response")
        results.extend(batch)
        if len(batch) < 100: return results
    raise RuntimeError("More than 10,000 issues; pagination limit requires explicit adjustment")


def normalize_issue(issue: dict, valid_ids: set):
    if "pull_request" in issue or issue.get("state_reason") == "not_planned": return None
    labels = {label.get("name") for label in issue.get("labels", [])}
    if "invalid" in labels or "withdrawn" in labels: return None
    data = parse_annotation(issue.get("body") or "")
    if not data or data["claim_id"] not in valid_ids: return None
    user = issue.get("user") or {}
    if user.get("type") == "Bot" or not user.get("login"): return None
    url = issue.get("html_url", "")
    if not url.startswith("https://github.com/"): return None
    data.update({"reviewer": user["login"], "url": url, "issue_number": issue["number"], "created_at": issue["created_at"], "updated_at": issue["updated_at"], "state": issue["state"], "author_association": issue.get("author_association", "NONE")})
    return data


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--repository", default=os.environ.get("GITHUB_REPOSITORY"))
    p.add_argument("--output", default=str(ROOT / "build/reviews.json"))
    p.add_argument("--fixture", help="Offline JSON issue list for testing")
    args = p.parse_args()
    claims, _, _ = load_corpus()
    if args.fixture:
        issues = json.loads(Path(args.fixture).read_text(encoding="utf-8"))
    elif args.repository:
        issues = fetch_issues(args.repository, os.environ.get("GITHUB_TOKEN", ""))
    else:
        issues = []
    valid_ids = {c["id"] for c in claims}
    rows = [r for issue in issues if (r := normalize_issue(issue, valid_ids)) is not None]
    target = Path(args.output)
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(json.dumps(rows, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Read {len(issues)} issues; retained {len(rows)} structured annotations. No changes sent to GitHub.")


if __name__ == "__main__": main()
