"""Synthetic HMAC model only; not production signatures or admission."""
import hashlib
import hmac
import json
import unittest
import uuid
FIELDS={"version","session_id","generation","target_id","check","issuer","artifact_digest","source"}
OWNERS={"old_writers_fenced":"infrastructure","audit_history_reconciled":"audit","operation_history_reconciled":"access_management"}
KEYS={k:("synthetic-test-key-"+k).encode() for k in OWNERS.values()}
def canonical(record):
    return json.dumps(record,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False).encode()
def sign(record,key):
    return hmac.new(key,canonical(record),hashlib.sha256).hexdigest()
def verify(record,tag,session,generation,target,check):
    if not isinstance(record,dict) or set(record)!=FIELDS or not isinstance(tag,str): return False
    if type(record["version"]) is not int or record["version"]!=1 or record["source"]!="SYNTHETIC": return False
    if type(record["generation"]) is not int or record["generation"]<=0: return False
    if (record["session_id"],record["generation"],record["target_id"],record["check"])!=(session,generation,target,check): return False
    if not isinstance(check,str) or check not in OWNERS or record["issuer"]!=OWNERS[check]: return False
    d=record["artifact_digest"]
    if not isinstance(d,str) or len(d)!=64 or any(c not in "0123456789abcdef" for c in d): return False
    return hmac.compare_digest(sign(record,KEYS[OWNERS[check]]),tag) if tag.isascii() else False
class EvidenceTests(unittest.TestCase):
    def setUp(self):
        self.s=str(uuid.uuid4()); self.t=str(uuid.uuid4())
        self.r=dict(version=1,session_id=self.s,generation=2,target_id=self.t,check="old_writers_fenced",issuer="infrastructure",artifact_digest="a"*64,source="SYNTHETIC")
        self.tag=sign(self.r,KEYS["infrastructure"])
    def valid(self,r=None,tag=None,s=None,g=2,t=None,check="old_writers_fenced"):
        return verify(self.r if r is None else r,self.tag if tag is None else tag,self.s if s is None else s,g,self.t if t is None else t,check)
    def test_valid(self): self.assertTrue(self.valid())
    def test_tamper(self):
        r=dict(self.r,artifact_digest="b"*64); self.assertFalse(self.valid(r))
    def test_wrong_key(self): self.assertFalse(self.valid(tag=sign(self.r,KEYS["audit"])))
    def test_context_replay(self):
        self.assertFalse(self.valid(s=str(uuid.uuid4())))
        self.assertFalse(self.valid(g=3))
        self.assertFalse(self.valid(t=str(uuid.uuid4())))
        self.assertFalse(self.valid(check="audit_history_reconciled"))
    def test_wrong_issuer_even_signed(self):
        r=dict(self.r,issuer="audit"); self.assertFalse(self.valid(r,sign(r,KEYS["audit"])))
    def test_live_claim(self):
        r=dict(self.r,source="LIVE"); self.assertFalse(self.valid(r,sign(r,KEYS["infrastructure"])))
    def test_missing_fields(self):
        for k in FIELDS:
            r=dict(self.r); del r[k]; self.assertFalse(self.valid(r))
if __name__=="__main__": unittest.main()
