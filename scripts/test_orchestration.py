import unittest

from orchestrate import validate


def task(task_id, dependencies=(), status="PENDING"):
    return {"id": task_id, "requirements": ["R1"], "agent": "A1", "dependencies": dependencies,
            "status": status, "attempts": 0, "acceptance": "result", "tests": "test",
            "evidence": ["verified run"], "blockers": []}


class TaskQueueTests(unittest.TestCase):
    def test_valid_order(self):
        self.assertEqual(set(validate([task("one"), task("two", ["one"])], {"R1"}, {"A1"})), {"one", "two"})

    def test_unknown_dependencies_and_cycles_fail(self):
        for tasks in ([task("one", ["missing"])], [task("one", ["two"]), task("two", ["one"])]):
            with self.subTest(tasks=tasks), self.assertRaises(ValueError):
                validate(tasks, {"R1"}, {"A1"})

    def test_verified_task_requires_verified_dependency(self):
        with self.assertRaisesRegex(ValueError, "unverified dependency"):
            validate([task("one"), task("two", ["one"], "VERIFIED")], {"R1"}, {"A1"})


if __name__ == "__main__":
    unittest.main()
