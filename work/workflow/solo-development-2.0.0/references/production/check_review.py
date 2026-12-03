"""Match milestone decisions to evidence captured for the agreed build."""
import argparse
import hashlib
import json
from pathlib import Path
import sys
from urllib.parse import urlsplit


REQUIRED = {
    "first-demo": {"route", "choice", "alternative", "art", "design"},
    "major-feedback": {"route", "change", "improvement", "retained"},
    "milestone": set(),
    "patch": set(),
}


def has_text(value):
    return isinstance(value, str) and bool(value.strip())


def delivery_types(contract):
    version = contract.get("workflow_version")
    if version in (None, "1.0.0") and "delivery" not in contract:
        if version is None and "workflow_version" in contract:
            raise ValueError("invalid workflow_version")
        return set()
    if version != "2.0.0":
        raise ValueError("unsupported or missing workflow_version for delivery")
    purposes = contract.get("delivery")
    if not isinstance(purposes, list) or not purposes or not all(
        isinstance(p, str) and p in REQUIRED for p in purposes
    ):
        raise ValueError("declare delivery purposes")
    types = set(purposes)
    if len(types) != len(purposes) or (len(types) > 1 and types != {"first-demo", "major-feedback"}):
        raise ValueError("use one purpose, or first-demo with major-feedback")
    return types


def unique_keys(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError(f"duplicate key: {key}")
        result[key] = value
    return result


def read_record(path):
    obj = json.loads(path.read_text(encoding="utf-8-sig"), object_pairs_hook=unique_keys)
    if not isinstance(obj, dict):
        raise ValueError("expected an object")
    return obj


def file_digest(root, name):
    if not isinstance(name, str) or not name.strip() or Path(name).is_absolute():
        raise ValueError(f"invalid relative path: {name!r}")
    path = (root / name).resolve()
    path.relative_to(root)
    if not path.is_file() or path.stat().st_size == 0:
        raise ValueError(f"missing or empty file: {name}")
    result = hashlib.sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            result.update(block)
    return result.hexdigest()


def source_identity(root, source):
    if has_text(source) and source.startswith(("https://", "http://")):
        if not urlsplit(source).hostname or any(ch.isspace() for ch in source):
            raise ValueError("invalid URL for entry or reference")
        return source
    return file_digest(root, source)


def build_stamp(root, contract, types):
    inputs, checks = contract.get("build_files"), contract.get("checks")
    if not isinstance(inputs, list) or not inputs or not all(isinstance(n, str) for n in inputs):
        raise ValueError("declare the build files")
    if len(set(inputs)) != len(inputs):
        raise ValueError("duplicate build file")
    if not isinstance(checks, dict) or not checks or not all(
        key.strip() and isinstance(role, str) and role.strip() for key, role in checks.items()
    ):
        raise ValueError("declare the required checks and owners")
    material = {"contract": contract, "inputs": {n: file_digest(root, n) for n in inputs}}
    if types & {"first-demo", "major-feedback"}:
        required = set.union(*(REQUIRED[p] for p in types))
        missing = required - checks.keys()
        if missing:
            raise ValueError(f"missing required checks: {', '.join(sorted(missing))}")
        material["entry"] = source_identity(root, contract.get("entry"))
        reference = contract.get("reference")
        if not isinstance(reference, dict) or not all(has_text(reference.get(k)) for k in ("source", "moment")):
            raise ValueError("locate the main reference and its comparable moment")
        material["reference"] = source_identity(root, reference["source"])
    if "major-feedback" in types:
        if not all(has_text(contract.get(key)) for key in ("target", "preserve")):
            raise ValueError("declare the intended improvement and the baseline strengths to preserve")
        previous = contract.get("previous_build_files")
        if not isinstance(previous, list) or not previous or not all(has_text(n) for n in previous):
            raise ValueError("declare preserved previous build files")
        if len(set(previous)) != len(previous):
            raise ValueError("duplicate previous build file")
        material["previous"] = {n: file_digest(root, n) for n in previous}
        if sorted(material["previous"].values()) == sorted(material["inputs"].values()):
            raise ValueError("previous and current build inputs are identical")
    canonical = json.dumps(material, ensure_ascii=False, sort_keys=True, separators=(",", ":"))
    return hashlib.sha256(canonical.encode()).hexdigest()


def match_proof(root, proof, stamp, digests):
    if not isinstance(proof, dict) or proof.get("build") != stamp:
        raise ValueError("missing or different build")
    files = proof.get("files")
    if not isinstance(files, dict) or not files:
        raise ValueError("missing evidence")
    for name, expected in files.items():
        if name not in digests:
            digests[name] = file_digest(root, name)
        if digests[name] != expected:
            raise ValueError(f"evidence changed: {name}")


def verify(root, checks, report, stamp, types):
    rows = report.get("checks")
    if not isinstance(rows, dict):
        raise ValueError("expected check results")
    unresolved = False
    blocked = False
    digests = {}
    for key in sorted(rows.keys() - checks.keys()):
        print(f"{key}: undeclared result; reconcile scope")
        unresolved = True
        if isinstance(rows[key], dict) and rows[key].get("outcome") == "block":
            blocked = True
    for key, owner in checks.items():
        row = rows.get(key)
        row = row if isinstance(row, dict) else {}
        outcome, note = row.get("outcome"), row.get("observation")
        if outcome == "block":
            blocked = True
            print(f"{key} ({owner}): BLOCK, {note or 'return to owner'}")
            continue
        try:
            if outcome != "pass" or not isinstance(note, str) or not note.strip():
                raise ValueError("missing observation or unresolved result")
            match_proof(root, row.get("proof"), stamp, digests)
            print(f"{key} ({owner}): evidence matches")
        except (OSError, ValueError) as error:
            unresolved = True
            print(f"{key} ({owner}): UNASSESSED, {error}")
    if "first-demo" in types and not blocked:
        actions = []
        results = []
        for key in ("choice", "alternative"):
            row = rows.get(key)
            if isinstance(row, dict) and has_text(row.get("action")):
                actions.append(row["action"].strip().casefold())
            if isinstance(row, dict) and has_text(row.get("observation")):
                results.append(row["observation"].strip().casefold())
        if len(set(actions)) != 2 or len(set(results)) != 2:
            print("UNASSESSED: record two distinct player actions and their observed consequences")
            unresolved = True
    if types & {"first-demo", "major-feedback"}:
        first_play = report.get("first_play")
        try:
            if not isinstance(first_play, dict) or not has_text(first_play.get("observation")):
                raise ValueError("record a first-play observation or an open question")
            if first_play.get("status") == "observed":
                match_proof(root, first_play.get("proof"), stamp, digests)
                print("First play: human observation recorded (review its scope)")
            elif first_play.get("status") == "pending":
                print("First play: pending; human understanding and preference unverified")
            elif first_play.get("status") == "not_applicable" and types == {"major-feedback"}:
                print("First play: outside this major-feedback target (review the recorded reason)")
            else:
                raise ValueError("first_play.status is invalid for this delivery purpose")
        except (OSError, ValueError) as error:
            print(f"First play: UNASSESSED, {error}")
            unresolved = True
    return 1 if blocked else 2 if unresolved else 0


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="action", required=True)
    create = commands.add_parser("stamp")
    create.add_argument("contract", type=Path)
    create.add_argument("evidence", nargs="+")
    check = commands.add_parser("verify")
    check.add_argument("contract", type=Path)
    check.add_argument("review", type=Path)
    check.add_argument("--for", dest="purposes", nargs="+", choices=REQUIRED,
                       help="intended delivery, supplied by the calling release step for 2.0.0")
    args = parser.parse_args()
    try:
        root = args.contract.resolve().parent
        contract = read_record(args.contract)
        types = delivery_types(contract)
        if args.action == "verify" and types != set(args.purposes or []):
            raise ValueError("requested delivery must match contract; 2.0.0 requires explicit --for")
        stamp = build_stamp(root, contract, types)
        if args.action == "stamp":
            files = {name: file_digest(root, name) for name in args.evidence}
            print(json.dumps({"build": stamp, "files": files}, ensure_ascii=False))
            return 0
        scope = ", ".join(sorted(types)) if types else "1.0.0 legacy only"
        print(f"Checking records for {scope}")
        return verify(root, contract["checks"], read_record(args.review), stamp, types)
    except (ValueError, OSError, RuntimeError) as error:
        print(f"UNASSESSED: {error}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    sys.exit(main())
