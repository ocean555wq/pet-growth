#!/usr/bin/env python3
"""Exercise a running backend against isolated smoke-test accounts and families."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import json
import struct
import sys
from threading import Barrier
from urllib.error import HTTPError, URLError
from urllib.parse import urlsplit
from urllib.request import HTTPRedirectHandler, Request, build_opener
from uuid import uuid4
import zlib


class SmokeFailure(Exception):
    pass


class NoRedirect(HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None


def png_fixture():
    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))

    header = struct.pack(">IIBBBBB", 2, 2, 8, 2, 0, 0, 0)
    rows = b"\x00\x00\x80\xff\xff\x80\x00" * 2
    return b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header) + chunk(b"IDAT", zlib.compress(rows)) + chunk(b"IEND", b"")


def photo_multipart(pet_id, request_id, shot_date, image):
    boundary = f"PetGrowthSmoke{uuid4().hex}"
    body = bytearray()
    fields = {"petId": pet_id, "clientRequestId": request_id, "shotDate": shot_date, "description": "Smoke photo"}
    for name, value in fields.items():
        body += f'--{boundary}\r\nContent-Disposition: form-data; name="{name}"\r\n\r\n{value}\r\n'.encode()
    body += f'--{boundary}\r\nContent-Disposition: form-data; name="file"; filename="smoke.png"\r\n'.encode()
    body += b"Content-Type: application/octet-stream\r\n\r\n" + image + f"\r\n--{boundary}--\r\n".encode()
    return bytes(body), f"multipart/form-data; boundary={boundary}"


class Smoke:
    def __init__(self, base, timeout):
        self.base = base.rstrip("/")
        self.timeout = timeout
        self.cases = 0

    def verify(self, label, condition):
        if not condition:
            raise SmokeFailure(label)
        self.cases += 1
        print(f"PASS {self.cases:02d} {label}", flush=True)

    def request(self, label, method, url, token=None, body=None, content_type=None):
        headers = {"Accept": "*/*"}
        if token is not None:
            headers["Authorization"] = "Bearer " + token
        if content_type is not None:
            headers["Content-Type"] = content_type
        request = Request(url, data=body, headers=headers, method=method)
        opener = build_opener(NoRedirect())
        try:
            with opener.open(request, timeout=self.timeout) as response:
                return response.status, response.headers, response.read()
        except HTTPError as error:
            with error:
                return error.code, error.headers, error.read()
        except (URLError, TimeoutError, OSError) as error:
            raise SmokeFailure(f"{label} (HTTP connection failed: {type(error).__name__})") from None

    def send(self, label, method, path, token=None, payload=None, multipart=None):
        body, content_type = None, None
        if multipart is not None:
            body, content_type = multipart
        if payload is not None:
            body = json.dumps(payload, ensure_ascii=False).encode()
            content_type = "application/json; charset=UTF-8"
        status, headers, raw = self.request(label, method, self.base + "/api/v1" + path, token, body, content_type)
        if status == 204:
            if raw:
                raise SmokeFailure(f"{label} (expected empty body for HTTP 204)")
            return status, None, None
        try:
            envelope = json.loads(raw)
        except (UnicodeDecodeError, json.JSONDecodeError):
            raise SmokeFailure(f"{label} (expected JSON envelope, HTTP {status})") from None
        if not isinstance(envelope, dict) or type(envelope.get("code")) is not int:
            raise SmokeFailure(f"{label} (invalid JSON envelope, HTTP {status})")
        if not isinstance(envelope.get("message"), str) or not envelope.get("traceId"):
            raise SmokeFailure(f"{label} (missing message or traceId, HTTP {status})")
        return status, envelope["code"], envelope.get("data")

    def call(self, label, method, path, *, status=200, code=0, **kwargs):
        actual_status, actual_code, data = self.send(label, method, path, **kwargs)
        expected_code = None if status == 204 else code
        expected_statuses = status if isinstance(status, tuple) else (status,)
        self.verify(f"{label} (HTTP {actual_status}, code {actual_code})",
                    actual_status in expected_statuses and actual_code == expected_code)
        return data

    def parallel(self, label, method, path, **kwargs):
        ready = Barrier(2, timeout=5)

        def send_after_both_are_ready():
            ready.wait()
            return self.send(label, method, path, **kwargs)

        with ThreadPoolExecutor(max_workers=2) as pool:
            futures = [pool.submit(send_after_both_are_ready) for _ in range(2)]
            return [future.result() for future in futures]

    def download(self, label, url):
        parts = urlsplit(url)
        if parts.scheme not in ("http", "https") or not parts.netloc:
            raise SmokeFailure(f"{label} (expected absolute media URL)")
        status, headers, body = self.request(label, "GET", url)
        self.verify(label, status == 200 and headers.get_content_type() == "image/png" and body.startswith(b"\x89PNG"))
        return body


def verify_api(smoke):
    call = smoke.call
    check = smoke.verify
    run_id = uuid4().hex[:16]
    password = "Smoke9" + uuid4().hex[:16]

    def register(name):
        account = f"smoke-{name.lower()}-{run_id}@example.com"
        result = call(f"register {name}", "POST", "/auth/register", status=201,
                      payload={"account": account, "password": password, "nickname": name})
        check(f"{name} receives tokens and an explicit null family", result.get("accessToken") and
              result.get("refreshToken") and "family" in result and result["family"] is None)
        return result, account

    admin_result, admin_account = register("SmokeAdmin")
    member_result, member_account = register("SmokeMember")
    outsider_result, _ = register("SmokeOutsider")
    admin = admin_result["accessToken"]
    member = member_result["accessToken"]
    outsider = outsider_result["accessToken"]
    admin_id, member_id = admin_result["user"]["id"], member_result["user"]["id"]
    family_name = f"Smoke family {run_id}"
    other_family_name = f"Smoke other {run_id}"

    call("protected endpoint needs a token", "GET", "/pets", status=401, code=10003)
    call("wrong password", "POST", "/auth/login", status=401, code=10002,
         payload={"account": admin_account, "password": "Wrong999"})
    call("duplicate account", "POST", "/auth/register", status=409, code=10001,
         payload={"account": admin_account, "password": password})
    call("current family before create", "GET", "/families/current", token=admin, status=(404, 403), code=20008)
    config = call("recognition settings available before joining", "GET", "/config/recognize", token=member)
    check("recognition settings have all five fields", set(config) ==
          {"modelVersion", "sampleMinCount", "threshold", "diffThreshold", "candidateLimit"})
    family = call("create family", "POST", "/families", token=admin, status=201, payload={"name": family_name})
    current = call("current family with the pre-create access token", "GET", "/families/current", token=admin)
    check("creator is current administrator", current["family"]["id"] == family["id"] and current["myRole"] == "ADMIN"
          and current["myUserId"] == admin_id and len(current["members"]) == 1)
    call("sole administrator cannot leave", "POST", "/families/leave", token=admin, status=409, code=20004)
    call("invalid invitation", "POST", "/families/join", token=member, status=422, code=20002,
         payload={"inviteCode": "INVALID"})
    old_invite = call("generate invitation", "POST", "/families/invite-code", token=admin)
    invite = call("rotate invitation", "POST", "/families/invite-code", token=admin)
    call("old invitation is immediately invalid", "POST", "/families/join", token=member, status=422, code=20002,
         payload={"inviteCode": old_invite["inviteCode"]})
    joined = call("join family", "POST", "/families/join", token=member, payload={"inviteCode": invite["inviteCode"]})
    current = call("current family with the pre-join access token", "GET", "/families/current", token=member)
    check("membership, role, and invitation usage are consistent", joined["myRole"] == "MEMBER" and
          current["family"]["id"] == family["id"] and current["myRole"] == "MEMBER" and len(current["members"]) == 2
          and current["family"]["inviteRemainingUses"] == invite["remainingUses"] - 1)
    call("member cannot generate an invitation", "POST", "/families/invite-code", token=member, status=403, code=40300)
    other_family = call("create a second independent family", "POST", "/families", token=outsider, status=201,
                        payload={"name": other_family_name})

    pet = call("member creates pet", "POST", "/pets", token=member, status=201,
               payload={"name": "Smoke cat", "type": "cat", "familyId": other_family["id"]})
    other_pet = call("administrator creates a second pet", "POST", "/pets", token=admin, status=201,
                     payload={"name": "Smoke dog", "type": "dog"})
    pet_id, other_pet_id = pet["id"], other_pet["id"]
    pets = call("list current family pets", "GET", "/pets", token=admin)
    check("pet list is family-scoped and ordered by ID", [item["id"] for item in pets] == [pet_id, other_pet_id] and
          type(pet_id) is int and pet["sampleCount"] == 0 and pet["recognizable"] is False)
    call("caller-supplied family ID cannot change tenant", "GET", f"/pets/{pet_id}?familyId={family['id']}",
         token=outsider, status=404, code=30001)
    call("member cannot edit a pet", "PATCH", f"/pets/{pet_id}", token=member, payload={"name": "Rejected"},
         status=403, code=40300)
    edited_pet = call("administrator partially edits a pet", "PATCH", f"/pets/{pet_id}", token=admin,
                      payload={"name": "Updated cat", "birthDate": "2024-01-02"})
    check("pet patch preserves unchanged fields", edited_pet["name"] == "Updated cat" and edited_pet["type"] == "cat"
          and edited_pet["birthDate"] == "2024-01-02")

    diary = call("administrator creates diary", "POST", "/diaries", token=admin, status=201,
                 payload={"petId": pet_id, "content": "Smoke diary one"})
    member_diary = call("member creates diary", "POST", "/diaries", token=member, status=201,
                        payload={"petId": pet_id, "content": "Smoke diary two"})
    diary_id, member_diary_id = diary["id"], member_diary["id"]
    call("outsider cannot read a diary", "GET", f"/diaries/{diary_id}", token=outsider, status=404, code=50004)
    call("member cannot edit another creator's diary", "PATCH", f"/diaries/{diary_id}", token=member,
         payload={"content": "Rejected"}, status=403, code=40300)
    edited_diary = call("member edits their own diary", "PATCH", f"/diaries/{member_diary_id}", token=member,
                        payload={"content": "Edited diary"})
    check("diary update returns full entry", edited_diary["content"] == "Edited diary" and
          edited_diary["createdBy"] == member_id and edited_diary["createdByActive"] is True)
    for page_number, wanted_id in [(1, member_diary_id), (2, diary_id)]:
        page = call(f"fetch diary page {page_number}", "GET",
                    f"/pets/{pet_id}/diaries?page={page_number}&size=1&sort=id,desc", token=admin)
        check(f"diary page {page_number} has its own entry and total", page["page"] == page_number and
              page["size"] == 1 and page["total"] == 2 and [item["id"] for item in page["list"]] == [wanted_id])
    call("sorting validates the whitelist", "GET", f"/pets/{pet_id}/diaries?sort=content,desc",
         token=admin, status=400, code=10005)
    call("administrator deletes another creator's diary", "DELETE", f"/diaries/{member_diary_id}", token=admin, status=204)
    call("deleting the same diary is idempotent", "DELETE", f"/diaries/{member_diary_id}", token=admin, status=204)
    call("deleted diary is no longer visible", "GET", f"/diaries/{member_diary_id}", token=admin, status=404, code=50004)

    image = png_fixture()
    upload = photo_multipart(pet_id, str(uuid4()), "2026-01-02", image)
    photo = call("upload a real PNG multipart", "POST", "/photos", token=member, multipart=upload, status=201)
    duplicate = call("sequential upload retry", "POST", "/photos", token=member, multipart=upload)
    photo_id = photo["id"]
    check("sequential retry returns the original photo", duplicate["id"] == photo_id and photo["petId"] == pet_id and
          photo["shotDate"] == "2026-01-02" and photo["mimeType"] == "image/png" and photo["sizeBytes"] == len(image))
    served = smoke.download("download signed original PNG", photo["url"])
    check("download preserves original bytes", served == image)
    smoke.download("download signed thumbnail PNG", photo["thumbUrl"])
    call("reject a file that cannot be decoded", "POST", "/photos", token=member, status=422, code=50201,
         multipart=photo_multipart(pet_id, str(uuid4()), "2026-01-02", b"This is not a photo."))

    parallel_upload = photo_multipart(pet_id, str(uuid4()), "2026-01-03", image)
    uploads = smoke.parallel("concurrent upload retry", "POST", "/photos", token=member, multipart=parallel_upload)
    outcomes = sorted((status, code) for status, code, _ in uploads)
    check(f"concurrent identical uploads return HTTP 200 and 201 (observed {outcomes})", outcomes == [(200, 0), (201, 0)])
    second_photo_id = uploads[0][2]["id"]
    check("concurrent retry produces one photo ID", second_photo_id == uploads[1][2]["id"] and second_photo_id != photo_id)
    for page_number, wanted_id in [(1, second_photo_id), (2, photo_id)]:
        page = call(f"fetch photo page {page_number}", "GET", f"/pets/{pet_id}/photos?page={page_number}&size=1", token=admin)
        check(f"photo page {page_number} is in capture-date order", page["total"] == 2 and page["page"] == page_number and
              [item["id"] for item in page["list"]] == [wanted_id])
    call("outsider cannot read photo metadata", "GET", f"/photos/{photo_id}", token=outsider, status=404, code=50001)

    sample = call("register existing photo as a sample", "POST", f"/pets/{pet_id}/samples", token=admin, status=201,
                  payload={"photoId": photo_id})
    sample_id = sample["id"]
    call("duplicate sample is rejected", "POST", f"/pets/{pet_id}/samples", token=admin, status=409, code=50002,
         payload={"photoId": photo_id})
    call("photo owner cannot unregister someone else's sample", "DELETE", f"/samples/{sample_id}", token=member,
         status=403, code=40300)
    call("cross-family sample delete has no effect", "DELETE", f"/samples/{sample_id}", token=outsider, status=204)
    samples = call("list registered samples", "GET", f"/pets/{pet_id}/samples", token=member)
    detail = call("fetch pet sample count", "GET", f"/pets/{pet_id}", token=member)
    check("sample metadata and pet count are in sync after outsider request", samples["total"] == 1 and
          [item["photoId"] for item in samples["list"]] == [photo_id] and samples["modelVersion"] == config["modelVersion"]
          and samples["sampleMinCount"] == config["sampleMinCount"] and detail["sampleCount"] == 1)
    call("sample-linked photo cannot be moved", "PATCH", f"/photos/{photo_id}", token=member, status=409, code=50003,
         payload={"petId": other_pet_id})
    call("sample-linked photo cannot be deleted", "DELETE", f"/photos/{photo_id}", token=admin, status=409, code=50003)
    call("unregister sample", "DELETE", f"/samples/{sample_id}", token=admin, status=204)
    call("sample unregistration is idempotent", "DELETE", f"/samples/{sample_id}", token=admin, status=204)
    edited_photo = call("photo owner moves the photo after unlinking", "PATCH", f"/photos/{photo_id}", token=member,
                        payload={"petId": other_pet_id, "description": "Moved smoke photo"})
    check("photo response reflects the move and unregistration", edited_photo["petId"] == other_pet_id and
          edited_photo["isSample"] is False and edited_photo["description"] == "Moved smoke photo")
    call("administrator deletes the moved photo", "DELETE", f"/photos/{photo_id}", token=admin, status=204)
    call("photo delete is idempotent", "DELETE", f"/photos/{photo_id}", token=admin, status=204)
    call("deleted photo is no longer visible", "GET", f"/photos/{photo_id}", token=admin, status=404, code=50001)

    logged_in_member = call("member signs in normally", "POST", "/auth/login",
                            payload={"account": member_account, "password": password})
    check("ordinary login returns family membership", logged_in_member["family"]["id"] == family["id"] and
          logged_in_member["family"]["myRole"] == "MEMBER")
    refreshed = call("refresh token returns a session", "POST", "/auth/refresh",
                     payload={"refreshToken": logged_in_member["refreshToken"]})
    check("refresh response has exactly the expected token fields", set(refreshed) ==
          {"accessToken", "refreshToken", "tokenType", "expiresIn"} and refreshed["tokenType"] == "Bearer" and
          refreshed["refreshToken"] != logged_in_member["refreshToken"])
    call("used refresh token is revoked", "POST", "/auth/refresh", status=401, code=10003,
         payload={"refreshToken": logged_in_member["refreshToken"]})
    call("refreshed access token is usable", "GET", "/families/current", token=refreshed["accessToken"])
    refresh_to_rotate = refreshed["refreshToken"]
    refreshes = smoke.parallel("same refresh token presented concurrently", "POST", "/auth/refresh",
                               payload={"refreshToken": refresh_to_rotate})
    outcomes = sorted((status, code) for status, code, _ in refreshes)
    check(f"concurrent refresh consumes the old token once (observed {outcomes})", outcomes == [(200, 0), (401, 10003)])
    refreshed = next(data for status, _, data in refreshes if status == 200)
    check("winning refresh yields a different refresh token", refreshed["refreshToken"] != refresh_to_rotate)
    call("winning concurrent refresh yields an authorized access token", "GET", "/families/current",
         token=refreshed["accessToken"])

    call("transfer administrator role", "POST", f"/families/members/{member_id}/transfer", token=admin)
    call("old administrator token has member permissions", "PATCH", f"/pets/{pet_id}", token=admin,
         payload={"name": "Rejected"}, status=403, code=40300)
    call("original member token immediately has admin permissions", "PATCH", f"/pets/{pet_id}", token=member,
         payload={"name": "Transfer verified"})
    call("new administrator removes the old administrator", "DELETE", f"/families/members/{admin_id}",
         token=member, status=204)
    call("removed member's old token sees no family", "GET", "/pets", token=admin, status=(404, 403), code=20008)
    old_diary = call("removed creator's diary remains available", "GET", f"/diaries/{diary_id}", token=member)
    check("removed diary creator is flagged and its record is retained", old_diary["createdBy"] == admin_id and
          old_diary["createdByActive"] is False)
    invite = call("new administrator can issue an invitation", "POST", "/families/invite-code", token=member)
    join_payload = {"inviteCode": invite["inviteCode"]}
    call("removed member may rejoin with the same token", "POST", "/families/join", token=admin, payload=join_payload)
    call("member can leave voluntarily", "POST", "/families/leave", token=admin, status=204)
    call("departed member's old token sees no family", "GET", "/families/current", token=admin,
         status=(404, 403), code=20008)
    call("departed member may rejoin again", "POST", "/families/join", token=admin, payload=join_payload)
    call("dissolution confirmation is enforced", "POST", "/families/dissolve", token=member,
         payload={"confirmName": "Incorrect family name"}, status=422, code=20005)
    call("administrator dissolves test family", "POST", "/families/dissolve", token=member,
         payload={"confirmName": family_name}, status=204)
    call("old pre-family token reports dissolution", "GET", "/families/current", token=admin, status=403, code=20007)
    call("token with a family claim reports dissolution", "GET", "/families/current", token=refreshed["accessToken"],
         status=403, code=20007)
    call("logout still works after dissolution", "POST", "/auth/logout", token=refreshed["accessToken"],
         payload={"refreshToken": refreshed["refreshToken"]}, status=204)
    call("logout revokes the member's other access token too", "GET", "/config/recognize", token=member,
         status=401, code=10003)
    call("logout revokes previously issued refresh token", "POST", "/auth/refresh", status=401, code=10003,
         payload={"refreshToken": refreshed["refreshToken"]})
    call("dissolve second test family", "POST", "/families/dissolve", token=outsider,
         payload={"confirmName": other_family_name}, status=204)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("base_url", nargs="?", default="http://127.0.0.1:8080", help="backend origin without /api/v1")
    parser.add_argument("--timeout", type=float, default=15, help="per-request timeout in seconds")
    options = parser.parse_args()
    parts = urlsplit(options.base_url)
    if parts.scheme not in ("http", "https") or not parts.netloc or parts.username or parts.password or parts.query or parts.fragment:
        parser.error("provide an HTTP(S) base URL without credentials, query, or fragment")
    if options.timeout <= 0:
        parser.error("--timeout must be positive")
    smoke = Smoke(options.base_url, options.timeout)
    try:
        verify_api(smoke)
    except SmokeFailure as error:
        print(f"FAIL after {smoke.cases} verified cases: {error}", file=sys.stderr)
        return 1
    except (KeyError, TypeError, ValueError, IndexError):
        print(f"FAIL after {smoke.cases} verified cases: unexpected response data shape", file=sys.stderr)
        return 1
    print(f"Verified {smoke.cases} cases against the running backend.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
