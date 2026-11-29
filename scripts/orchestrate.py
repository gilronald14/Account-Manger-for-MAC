import argparse
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def read(path):
    return json.loads((ROOT / path).read_text(encoding="utf-8"))


def validate(tasks, requirements, agents):
    indexed = {task["id"]: task for task in tasks}
    if len(indexed) != len(tasks):
        raise ValueError("Duplicate task ID")
    visiting = set()
    visited = set()

    def visit(task_id):
        if task_id in visited:
            return
        if task_id in visiting:
            raise ValueError(f"Dependency cycle at {task_id}")
        visiting.add(task_id)
        task = indexed[task_id]
        if task["agent"] not in agents or not set(task["requirements"]) <= requirements:
            raise ValueError(f"{task_id}: invalid owner or requirement")
        if task["status"] not in {"PENDING", "READY", "IN_PROGRESS", "REVIEW_REQUIRED", "VERIFIED", "BLOCKED"}:
            raise ValueError(f"{task_id}: invalid status")
        if task["attempts"] < 0 or not task["acceptance"] or not task["tests"]:
            raise ValueError(f"{task_id}: incomplete acceptance criteria")
        if task["status"] == "VERIFIED" and not task["evidence"]:
            raise ValueError(f"{task_id}: missing verification evidence")
        if task["status"] == "BLOCKED" and not task["blockers"]:
            raise ValueError(f"{task_id}: missing blocker")
        for dep in task["dependencies"]:
            if dep not in indexed:
                raise ValueError(f"{task_id}: unknown dependency {dep}")
            visit(dep)
            if task["status"] == "VERIFIED" and indexed[dep]["status"] != "VERIFIED":
                raise ValueError(f"{task_id}: unverified dependency {dep}")
        visiting.remove(task_id)
        visited.add(task_id)

    for task_id in indexed:
        visit(task_id)
    return indexed


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("action", choices=["validate", "next", "resume"])
    args = parser.parse_args()
    tasks = read("orchestration/TASK_QUEUE.yaml")["tasks"]
    agents = read("orchestration/AGENTS_REGISTRY.yaml")["agents"]
    requirements = {item["id"] for item in read("REQUIREMENTS.yaml")["requirements"]}
    by_id = validate(tasks, requirements, agents)
    ready = sorted(
        (task for task in tasks if task["status"] in {"PENDING", "READY"} and not task["blockers"]
         and all(by_id[dep]["status"] == "VERIFIED" for dep in task["dependencies"])),
        key=lambda task: (task["priority"], task["id"]),
    )
    if args.action == "validate":
        print(f"Validated {len(tasks)} tasks.")
    elif args.action == "next":
        print(json.dumps(ready, indent=2))
    else:
        print((ROOT / "CHECKPOINT.yaml").read_text(encoding="utf-8").strip())
        print(json.dumps({"ready": ready, "active": [
            task for task in tasks if task["status"] == "IN_PROGRESS"
        ]}, indent=2))


if __name__ == "__main__":
    main()
