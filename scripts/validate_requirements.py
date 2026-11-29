import json
import re
from pathlib import Path

root = Path(__file__).resolve().parents[1]
spec = (root / "MASTER_PROMPT.md").read_text(encoding="utf-8")
sections = set(re.findall(r"^## (\d+)\. ", spec, re.M))
sections.update(re.findall(r"^## (41\.\d+)", spec, re.M))
registry = json.loads((root / "REQUIREMENTS.yaml").read_text(encoding="utf-8"))
requirements = registry["requirements"]
ids = {item["id"] for item in requirements}
assert len(ids) == len(requirements), "Duplicate requirement IDs"
assert {item["section"] for item in requirements} == sections, "Missing specification sections"

for item in requirements:
    assert item["status"] in {"PLANNED", "IMPLEMENTED", "VERIFIED", "ADAPTED", "BLOCKED", "RESTRICTED"}, item
    assert item["description"] and item["remaining"], item
    for path in item["references"] + item["tests"]:
        assert (root / path).is_file(), f'{item["id"]}: {path} missing'
    if item["status"] in {"IMPLEMENTED", "VERIFIED", "ADAPTED"}:
        assert item["references"], item
    if item["status"] == "VERIFIED":
        assert item["tests"] and item["evidence"], item

checkpoint = (root / "CHECKPOINT.yaml").read_text(encoding="utf-8")
for key in ("milestone", "branch", "previous_verified_commit", "physical_m1", "blockers", "next_task"):
    assert re.search(rf"^{key}: .+", checkpoint, re.M), f"Missing checkpoint field {key}"
for document in registry["required_documents"]:
    assert (root / document).is_file(), f"Missing project document {document}"
print(f"Validated {len(ids)} requirement records and the recovery checkpoint.")
