"""Offline recovery evidence shape gate. Never authorizes live admission."""
import copy
import re
import unittest

CHECKS = ("admission_closed","old_writers_fenced","uncertain_commits_reconciled",
          "external_generation_advanced","restore_quarantined","audit_history_reconciled",
          "operation_history_reconciled","outbox_history_reconciled","owners_verified",
          "local_generation_installed","recovery_authorization_recorded")
def assess(record):
    errors=[]
    if not isinstance(record,dict) or set(record)!={"version","source","previous_generation","external_generation","local_generation","checks"}:
        return {"status":"BLOCKED","execution_allowed":False,"errors":["invalid record shape"]}
    if type(record["version"]) is not int or record["version"]!=1 or record["source"]!="SYNTHETIC":
        errors.append("unsupported version or source")
    old,new,local=(record[k] for k in ("previous_generation","external_generation","local_generation"))
    if not all(type(x) is int and x>0 for x in (old,new,local)) or not (new>old and local==new):
        errors.append("generation mismatch")
    checks=record["checks"]
    if not isinstance(checks,dict) or set(checks)!=set(CHECKS):
        errors.append("incomplete check inventory")
    else:
        for name,item in checks.items():
            if not isinstance(item,dict) or set(item)!={"status","evidence_digest"} or item["status"]!="PASS" or not isinstance(item["evidence_digest"],str) or not re.fullmatch("[0-9a-f]{64}",item["evidence_digest"]):
                errors.append(name+": missing or invalid evidence")
    return {"status":"BLOCKED" if errors else "MODEL_COMPLETE","execution_allowed":False,"errors":errors}

def fixture():
    return {"version":1,"source":"SYNTHETIC","previous_generation":1,"external_generation":2,"local_generation":2,
            "checks":{k:{"status":"PASS","evidence_digest":"a"*64} for k in CHECKS}}

class RecoveryGateTests(unittest.TestCase):
    def test_complete_never_opens(self):
        self.assertEqual(assess(fixture()),{"status":"MODEL_COMPLETE","execution_allowed":False,"errors":[]})
    def test_missing_each_check(self):
        for k in CHECKS:
            with self.subTest(k=k):
                r=fixture(); del r["checks"][k]; self.assertEqual(assess(r)["status"],"BLOCKED")
    def test_unknown_or_failed_each_check(self):
        for k in CHECKS:
            for status in ("UNKNOWN","FAIL"):
                with self.subTest(k=k,status=status):
                    r=fixture(); r["checks"][k]["status"]=status; self.assertEqual(assess(r)["status"],"BLOCKED")
    def test_generation(self):
        for old,new,local in ((2,2,2),(3,2,2),(1,2,1),(True,2,2),(1,"2",2),(0,2,2)):
            with self.subTest(values=(old,new,local)):
                r=fixture(); r.update(previous_generation=old,external_generation=new,local_generation=local)
                self.assertEqual(assess(r)["status"],"BLOCKED")
    def test_invalid_digest(self):
        for k in CHECKS:
            r=fixture(); r["checks"][k]["evidence_digest"]="invalid"; self.assertEqual(assess(r)["status"],"BLOCKED")
    def test_live_claim_and_extra_fields(self):
        r=fixture(); r["source"]="LIVE"; self.assertEqual(assess(r)["status"],"BLOCKED")
        r=fixture(); r["checks"]["extra"]={}; self.assertEqual(assess(r)["status"],"BLOCKED")
    def test_malformed(self):
        for r in (None,[],{},{"version":1}): self.assertEqual(assess(r)["status"],"BLOCKED")
if __name__=="__main__": unittest.main()
