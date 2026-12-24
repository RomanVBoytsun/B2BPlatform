"""Local test controls only; no service integration credit."""
import hashlib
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
    if case not in ("Z02-IT-05","Z02-IT-06","Z02-IT-07"):
        raise ValueError("Unknown scenario")
    if len(commit)!=40 or any(c not in "0123456789abcdef" for c in commit):
        raise ValueError("Expected full commit SHA")
    if not isinstance(run,str) or not run.strip():
        raise ValueError("Run reference required")
    if not isinstance(checks,dict) or not checks or any(type(v) is not bool for v in checks.values()):
        raise ValueError("Boolean checks required")
    payload={"version":1,"case":case,"commit":commit,"run":run,"source":"SYNTHETIC","status":"MODEL_PASS" if all(checks.values()) else "MODEL_FAIL","checks":dict(checks)}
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
        e=envelope("Z02-IT-05","a"*40,"synthetic-run",{"a":True,"b":False})
        self.assertEqual(e["payload"]["status"],"MODEL_FAIL")
        self.assertEqual(e["sha256"],digest(e["payload"]))
        self.assertEqual(digest({"a":1,"b":2}),digest({"b":2,"a":1}))
        e["payload"]["checks"]["b"]=True
        self.assertNotEqual(e["sha256"],digest(e["payload"]))
    def test_invalid(self):
        for checks in ({}, {"a":1}):
            with self.assertRaises(ValueError):
                envelope("Z02-IT-05","a"*40,"synthetic-run",checks)

if __name__=="__main__":
    unittest.main()
