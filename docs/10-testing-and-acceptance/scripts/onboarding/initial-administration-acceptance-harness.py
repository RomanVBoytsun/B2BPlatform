"""Acceptance oracle skeleton. Model self-tests are NOT integration evidence."""
import unittest
from dataclasses import dataclass

@dataclass(frozen=True)
class Observation:
    outcome: str
    prohibition: bool
    role_count: int
    bootstrap_count: int
    committed_outbox_count: int
    unrelated_pair_unchanged: bool
    replay_role_count: int

def verify(case, o):
    if case not in ("ONBOARDING-IT-05", "ONBOARDING-IT-06", "ONBOARDING-IT-07"):
        raise ValueError("Unknown scenario")
    expected = 1 if case == "ONBOARDING-IT-07" else 0
    checks = {
        "outcome": o.outcome == ("COMMITTED" if expected else "CANCELLED_NO_EFFECT"),
        "durable_prohibition": expected == 1 or o.prohibition is True,
        "role_count": o.role_count == expected,
        "bootstrap_count": o.bootstrap_count == expected,
        "committed_outbox_count": o.committed_outbox_count == expected,
        "unrelated_pair": o.unrelated_pair_unchanged is True,
        "replay_role_count": o.replay_role_count == expected,
    }
    return checks

def evaluate(case, observation=None):
    if observation is None:
        return {"case":case, "status":"BLOCKED", "reason":"Authoritative service adapter unavailable"}
    checks = verify(case, observation)
    return {"case":case, "status":"MODEL_PASS" if all(checks.values()) else "MODEL_FAIL", "checks":checks}

class OracleTests(unittest.TestCase):
    def test_cancel(self):
        for case in ("ONBOARDING-IT-05","ONBOARDING-IT-06"):
            self.assertEqual(evaluate(case,Observation("CANCELLED_NO_EFFECT",True,0,0,0,True,0))["status"],"MODEL_PASS")
    def test_commit(self):
        self.assertEqual(evaluate("ONBOARDING-IT-07",Observation("COMMITTED",False,1,1,1,True,1))["status"],"MODEL_PASS")
    def test_mutations(self):
        from dataclasses import replace
        good=Observation("CANCELLED_NO_EFFECT",True,0,0,0,True,0)
        for field,value in (("outcome","UNKNOWN"),("prohibition",False),("role_count",1),("bootstrap_count",1),("committed_outbox_count",1),("unrelated_pair_unchanged",False),("replay_role_count",1)):
            with self.subTest(field=field):
                self.assertEqual(evaluate("ONBOARDING-IT-06",replace(good,**{field:value}))["status"],"MODEL_FAIL")
    def test_missing_adapter(self):
        self.assertEqual(evaluate("ONBOARDING-IT-05")["status"],"BLOCKED")

if __name__ == "__main__":
    unittest.main()
