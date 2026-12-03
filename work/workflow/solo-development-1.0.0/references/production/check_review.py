"""Match milestone decisions to evidence captured for the agreed build."""
import argparse
import hashlib
import json
from pathlib import Path
import sys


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


def build_stamp(root, contract):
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
    canonical = json.dumps(material, ensure_ascii=False, sort_keys=True, separators=(",", ":"))
    return hashlib.sha256(canonical.encode()).hexdigest()


def verify(root, checks, report, stamp):
    rows = report.get("checks")
    if not isinstance(rows, dict):
        raise ValueError("expected check results")
    unresolved = False
    blocked = False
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
            proof = row.get("proof")
            if not isinstance(proof, dict) or proof.get("build") != stamp:
                raise ValueError("missing or different build")
            files = proof.get("files")
            if not isinstance(files, dict) or not files:
                raise ValueError("missing evidence")
            for name, expected in files.items():
                if file_digest(root, name) != expected:
                    raise ValueError(f"evidence changed: {name}")
            print(f"{key} ({owner}): evidence matches")
        except (OSError, ValueError) as error:
            unresolved = True
            print(f"{key} ({owner}): UNASSESSED, {error}")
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
    args = parser.parse_args()
    try:
        root = args.contract.resolve().parent
        contract = read_record(args.contract)
        stamp = build_stamp(root, contract)
        if args.action == "stamp":
            files = {name: file_digest(root, name) for name in args.evidence}
            print(json.dumps({"build": stamp, "files": files}, ensure_ascii=False))
            return 0
        return verify(root, contract["checks"], read_record(args.review), stamp)
    except (ValueError, OSError, RuntimeError) as error:
        print(f"UNASSESSED: {error}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    sys.exit(main())
