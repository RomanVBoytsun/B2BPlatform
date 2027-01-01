"""Reference vectors, not the production serializer. Python retains exact int64."""
import datetime as dt
import hashlib
import json
import re

TIME = re.compile(r"^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-5][0-9](\.[0-9]{1,6})?(Z|[+-][0-9]{2}:[0-9]{2})$")
def digest(producer, submission):
    value = dict(submission)
    if not TIME.fullmatch(value["occurredAt"]):
        raise ValueError("timestamp precision or format")
    value["occurredAt"] = dt.datetime.fromisoformat(value["occurredAt"].replace("Z","+00:00")).astimezone(dt.timezone.utc).isoformat(timespec="microseconds").replace("+00:00","Z")
    canonical = json.dumps({"producerServiceId":producer,"submission":value},sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)
    return hashlib.sha256(canonical.encode("utf-8")).hexdigest()

base = {"occurredAt":"2026-12-27T10:00:00Z","recoveryGeneration":9007199254740993,"actorReference":"П1"}
expected = hashlib.sha256('{"producerServiceId":"p","submission":{"actorReference":"П1","occurredAt":"2026-12-27T10:00:00.000000Z","recoveryGeneration":9007199254740993}}'.encode()).hexdigest()
assert digest("p",base)==expected
assert digest("p",{**base,"occurredAt":"2026-12-27T13:00:00.000000+03:00"})==expected
assert digest("p",{**base,"recoveryGeneration":9007199254740992})!=expected
assert digest("p",{**base,"details":None})!=expected
assert digest("other",base)!=expected
try:
    digest("p",{**base,"occurredAt":"2026-12-27T10:00:00.1234567Z"})
except ValueError:
    pass
else:
    raise AssertionError("loss of timestamp precision accepted")
print("PASS: canonical audit digest exact timestamp, int64, Unicode, null and producer")
