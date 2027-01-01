"""Local test controls only; no service integration credit."""
import hashlib
import importlib.util
from pathlib import Path
import sys

spec = importlib.util.spec_from_file_location("initial_administration_oracle", Path(__file__).with_name("initial-administration-acceptance-harness.py"))
oracle = importlib.util.module_from_spec(spec)
sys.modules[spec.name] = oracle
spec.loader.exec_module(oracle)

def model_checks(case):
    return oracle.verify(case, oracle.Observation("UNKNOWN", False, 0, 0, 0, False, 0))

import json
import threading
import unittest

class Barrier:
    def __init__(self):
        self.arrived = threading.Event()
        self.released = threading.Event()
        self.lock = threading.Lock()
        self.used = False

    def checkpoint(self, timeout):
        with self.lock:
            if self.used:
                raise RuntimeError("Barrier is single-use")
            self.used = True
            self.arrived.set()
        if not self.released.wait(timeout):
            raise TimeoutError("Release not observed")

    def await_arrival(self, timeout):
        if not self.arrived.wait(timeout):
            raise TimeoutError("Arrival not observed")

    def release(self):
        if not self.arrived.is_set():
            raise RuntimeError("Cannot release before arrival")
        self.released.set()

def digest(payload):
    raw = json.dumps(payload, sort_keys=True, separators=(",",":"), ensure_ascii=False, allow_nan=False).encode("utf-8")
    return hashlib.sha256(raw).hexdigest()

def envelope(case, commit, run, checks):
    if case not in ("ONBOARDING-IT-05","ONBOARDING-IT-06","ONBOARDING-IT-07"):
        raise ValueError("Unknown scenario")
    if len(commit)!=40 or any(c not in "0123456789abcdef" for c in commit):
        raise ValueError("Expected full commit SHA")
    if not isinstance(run,str) or not run.strip():
        raise ValueError("Run reference required")
    if not isinstance(checks,dict) or not checks or any(type(v) is not bool for v in checks.values()):
        raise ValueError("Boolean checks required")
    if set(checks) != set(model_checks(case)):
        raise ValueError("Incomplete or unknown assertion set")
    payload={"version":2,"case":case,"commit":commit,"run":run,"source":"SYNTHETIC","status":"MODEL_PASS" if all(checks.values()) else "MODEL_FAIL","checks":dict(checks)}
    return {"payload":payload,"sha256":digest(payload)}

class ControlsTests(unittest.TestCase):
    def test_order(self):
        b=Barrier()
        done=threading.Event()
        errors=[]
        def worker():
            try:
                b.checkpoint(3)
                done.set()
            except Exception as exc:
                errors.append(exc)
        t=threading.Thread(target=worker)
        t.start()
        try:
            b.await_arrival(2)
            self.assertFalse(done.is_set())
            b.release()
        finally:
            t.join(4)
        self.assertFalse(t.is_alive())
        self.assertFalse(errors)
        self.assertTrue(done.is_set())
    def test_early_release(self):
        with self.assertRaises(RuntimeError):
            Barrier().release()
    def test_timeout(self):
        with self.assertRaises(TimeoutError):
            Barrier().await_arrival(0)
        b=Barrier()
        with self.assertRaises(TimeoutError):
            b.checkpoint(0)
        with self.assertRaises(RuntimeError):
            b.checkpoint(0)
    def test_digest(self):
        e=envelope("ONBOARDING-IT-05","a"*40,"synthetic-run",model_checks("ONBOARDING-IT-05"))
        self.assertEqual(e["payload"]["status"],"MODEL_FAIL")
        self.assertEqual(e["sha256"],digest(e["payload"]))
        self.assertEqual(digest({"a":1,"b":2}),digest({"b":2,"a":1}))
        e["payload"]["checks"]["outcome"]=True
        self.assertNotEqual(e["sha256"],digest(e["payload"]))
    def test_complete(self):
        for case in ("ONBOARDING-IT-05", "ONBOARDING-IT-06", "ONBOARDING-IT-07"):
            checks = dict.fromkeys(model_checks(case), True)
            self.assertEqual(envelope(case,"a"*40,"synthetic-run",checks)["payload"]["status"],"MODEL_PASS")
            for key in checks:
                with self.subTest(case=case,key=key):
                    with self.assertRaises(ValueError):
                        envelope(case,"a"*40,"synthetic-run",{k:v for k,v in checks.items() if k!=key})
            with self.assertRaises(ValueError):
                envelope(case,"a"*40,"synthetic-run",dict(checks,unknown=True))
    def test_invalid(self):
        for checks in ({}, {"a":1}):
            with self.assertRaises(ValueError):
                envelope("ONBOARDING-IT-05","a"*40,"synthetic-run",checks)

if __name__=="__main__":
    unittest.main()
