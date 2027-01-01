"""Synthetic cutover state machine. No production writer authorization."""
import hashlib
import json
import unittest
from dataclasses import dataclass
OWNERS={"source_fenced":"infrastructure","target_quarantined":"infrastructure","generation_current":"recovery_authority","audit_reconciled":"audit","operations_reconciled":"access_management","identity_reconciled":"workforce","tenant_reconciled":"tenant_lifecycle","invitation_reconciled":"tenant_lifecycle","outbox_reconciled":"event_transport"}
def manifest_digest(records):
    return hashlib.sha256(json.dumps(records,sort_keys=True,separators=(",",":"),allow_nan=False).encode()).hexdigest()
@dataclass
class Cutover:
    session:str
    generation:int
    target:str
    state:str="QUARANTINED"
    digest:str=""
    @property
    def execution_allowed(self): return False
    def close(self):
        self.state="CLOSED"; self.digest=""
    def reconcile(self,records):
        if self.state!="QUARANTINED": return False
        if not isinstance(records,dict) or set(records)!=set(OWNERS): self.close(); return False
        for k,owner in OWNERS.items():
            expected={"session":self.session,"generation":self.generation,"target":self.target,"owner":owner,"source":"SYNTHETIC","result":"PASS"}
            if records[k]!=expected or type(records[k].get("generation")) is not int:
                self.close(); return False
        self.digest=manifest_digest(records); self.state="MODEL_RECONCILED"; return True
    def approve(self,actor,digest):
        if self.state!="MODEL_RECONCILED" or actor!="independent_authorizer" or digest!=self.digest:
            self.close(); return False
        self.state="MODEL_AUTHORIZED"; return True
    def enable(self):
        self.close(); return False
class Tests(unittest.TestCase):
    def setUp(self):
        self.c=Cutover("s",2,"t")
        self.r={k:dict(session="s",generation=2,target="t",owner=v,source="SYNTHETIC",result="PASS") for k,v in OWNERS.items()}
    def test_complete(self):
        self.assertTrue(self.c.reconcile(self.r))
        self.assertTrue(self.c.approve("independent_authorizer",self.c.digest))
        self.assertFalse(self.c.execution_allowed)
        self.assertFalse(self.c.enable())
        self.assertEqual(self.c.state,"CLOSED")
    def test_missing_each(self):
        for k in OWNERS:
            c=Cutover("s",2,"t"); r=dict(self.r); del r[k]
            self.assertFalse(c.reconcile(r)); self.assertEqual(c.state,"CLOSED")
    def test_extra(self):
        self.r["extra"]={}; self.assertFalse(self.c.reconcile(self.r))
    def test_unknown_each(self):
        for k in OWNERS:
            c=Cutover("s",2,"t"); r=dict(self.r); r[k]=dict(r[k],result="UNKNOWN")
            self.assertFalse(c.reconcile(r))
    def test_wrong_context(self):
        for field,value in (("session","old"),("generation",1),("target","other"),("owner","other"),("source","LIVE")):
            c=Cutover("s",2,"t"); r=dict(self.r); r["source_fenced"]=dict(r["source_fenced"],**{field:value})
            self.assertFalse(c.reconcile(r))
    def test_wrong_approver(self):
        self.assertTrue(self.c.reconcile(self.r)); self.assertFalse(self.c.approve("allocator",self.c.digest))
    def test_wrong_digest(self):
        self.assertTrue(self.c.reconcile(self.r)); self.assertFalse(self.c.approve("independent_authorizer","wrong"))
    def test_no_reopen(self):
        self.c.close(); self.assertFalse(self.c.reconcile(self.r)); self.assertFalse(self.c.execution_allowed)
if __name__=="__main__": unittest.main()
