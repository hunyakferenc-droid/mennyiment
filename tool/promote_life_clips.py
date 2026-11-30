"""Stage explicitly approved REVIEW clips for the normal local asset catalog."""
import argparse
import hashlib
import json
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REVIEW_DIRS = [
    ROOT / "tool/menti_alive/review_assets",
    ROOT / "tool/menti_animation_studio/review_assets",
]
CATALOG = ROOT / "assets/menti_life/catalog.json"
PUBSPEC = ROOT / "pubspec.yaml"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("approvals", type=Path)
    parser.add_argument("--apply", action="store_true", help="Write the locally validated release assets")
    args = parser.parse_args()
    approvals = json.loads(args.approvals.read_text(encoding="utf-8"))
    if not isinstance(approvals, list) or not approvals:
        raise SystemExit("Supply a nonempty array of owner-reviewed entries.")
    candidates = {
        item["id"]: (folder / Path(item["asset"]).name, item)
        for folder in REVIEW_DIRS
        for item in json.loads((folder / "catalog.json").read_text())["clips"]
    }
    catalog = json.loads(CATALOG.read_text(encoding="utf-8"))
    pending = []
    ids = {clip["id"] for clip in catalog["clips"]}
    for decision in approvals:
        clip_id = decision["id"]
        if clip_id not in candidates or clip_id in ids:
            raise SystemExit(f"Unknown or duplicate candidate: {clip_id}")
        ids.add(clip_id)
        source, original = candidates[clip_id]
        payload = source.read_bytes()
        digest = hashlib.sha256(payload).hexdigest()
        flags = ("ownerApproved", "rightsVerified", "identityVerified", "backgroundApproved")
        if (digest != original["sha256"] or digest != decision.get("sha256")
            or len(payload) != original["bytes"] or decision.get("lookId") != original["lookId"]
            or any(decision.get(flag) is not True for flag in flags)
            or not str(decision.get("approvedBy", "")).strip()
            or not str(decision.get("rightsReference", "")).strip()):
            raise SystemExit(f"Approval, identity or bytes incomplete for {clip_id}")
        date.fromisoformat(decision["approvedAt"])
        fields = ("id", "lookId", "reaction", "asset", "sha256", "bytes",
                  "durationMs", "width", "height", "version", "audio")
        approved = {key: original[key] for key in fields}
        approved.update({key: decision[key] for key in (*flags, "approvedBy", "approvedAt", "rightsReference")})
        target = ROOT / approved["asset"]
        if target.exists() and target.read_bytes() != payload:
            raise SystemExit(f"Conflicting release file: {target.relative_to(ROOT)}")
        pending.append((target, payload, approved))
    for target, _, approved in pending:
        print(f"{approved['lookId']} / {approved['reaction']}: {target.relative_to(ROOT)}")
    if not args.apply:
        print("Validation only. Pass --apply to stage the owner-reviewed files locally.")
        return
    for target, payload, _ in pending:
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(payload)
    catalog["clips"].extend(clip for _, _, clip in pending)
    catalog["note"] = "Only explicit owner-reviewed, hash-matched local assets."
    CATALOG.write_text(json.dumps(catalog, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    spec = PUBSPEC.read_text(encoding="utf-8")
    asset = "    - assets/menti_life/clips/"
    if asset not in spec:
        marker = "    - assets/menti_life/catalog.json\n"
        PUBSPEC.write_text(spec.replace(marker, marker + asset + "\n", 1), encoding="utf-8")
    print("Staged locally. Review the diff and run the media integrity and Flutter checks.")


if __name__ == "__main__":
    main()
