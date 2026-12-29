local fs = require("@lune/fs")
local serde = require("@lune/serde")
local now = 1800000000000
local create = assert(loadstring("local DateTime = ...\n" .. fs.readFile("lib/KeyVerifier.luau")))({
    now = function() return { UnixTimestampMillis = now } end,
})
local http = {
    JSONDecode = function(_, body) return serde.decode("json", body) end,
    JSONEncode = function(_, data) return serde.encode("json", data) end,
}
local response, sent
local checks = create(http, function(name)
    assert(name == "request")
    return function(options)
        sent = options
        return response
    end
end)

for _, url in ipairs({ "http://example.com", "https://", "file://test", "https://a.b@c.d",
    "https://some..site", "https://x.com\n", "https://x.y:99999", "https://x.y\\@example.com" }) do
    assert(not pcall(checks.Endpoint, url))
end
local endpoint = "https://example.org/v1/check"
local verify = checks.Endpoint(endpoint)
response = { StatusCode = 200, Body = '{"valid":true,"session":"short-lived"}' }
local accepted, session = verify("candidate")
assert(accepted and session == "short-lived")
assert(sent.Url == endpoint and sent.Method == "POST" and http:JSONDecode(sent.Body).key == "candidate")
for _, status in ipairs({ 201, 301, 401, 403, 404, 429, 500 }) do
    response.StatusCode = status
    assert(not verify("candidate"))
end
for _, body in ipairs({ "false", "{}", '{"valid":"true"}', '{"valid":1}', '{"valid":false}', "[]", "bad json" }) do
    response = { StatusCode = 200, Body = body }
    local ok, result = pcall(verify, "candidate")
    assert(not ok or result == false)
end
local work = checks.WorkInk(145)
local info = { linkId = 145, expiresAfter = now + 1000, token = "sample" }
local function submit()
    response.Body = http:JSONEncode({ valid = true, info = info })
    return work("sample")
end
assert(submit() and sent.Url == "https://work.ink/_api/v2/token/isValid/sample")
assert(not work("sample?test=1"))
info.linkId = 144
assert(not submit())
info.linkId = 145
info.token = "different"
assert(not submit())
info.token = "sample"
info.expiresAfter = now
assert(not submit())
local sdk = checks.Luarmor({ check_key = function(value) return { code = value } end })
assert(sdk("KEY_VALID"))
for _, code in ipairs({ "KEY_EXPIRED", "KEY_BANNED", "KEY_INVALID", "UNKNOWN" }) do
    assert(not sdk(code))
end
print("Key verifier checks passed")
