return function(HttpService, runtime)
    local verifier = {}

    function verifier.IsLink(url)
        if type(url) ~= "string" or #url > 4096 or url:find("[%c%s\\]") then
            return false
        end
        local origin = url:match("^https://([^/?#]+)")
        if not origin or origin:find("@", 1, true) then
            return false
        end
        local host, port = origin:match("^([%w%.%-]+):(%d+)$")
        if port and (tonumber(port) < 1 or tonumber(port) > 65535) then
            return false
        end
        host = host or origin
        return host:match("^[%w][%w%.%-]*%.[%a]+$") ~= nil and not host:find("..", 1, true)
    end

    local function send(options)
        local request = runtime("request") or runtime("http_request")
        if not request then
            return nil, "unavailable"
        end
        local ok, response = pcall(request, options)
        if not ok or type(response) ~= "table" then
            return nil, "unavailable"
        end
        local status = response.StatusCode
        if status == 429 then
            return nil, "limited"
        end
        if status == 401 or status == 403 then
            return nil, "invalid"
        end
        if status ~= 200 or response.Success == false or type(response.Body) ~= "string" or #response.Body > 65536 then
            return nil, "unavailable"
        end
        local decoded, data = pcall(HttpService.JSONDecode, HttpService, response.Body)
        if not decoded or type(data) ~= "table" or type(data.valid) ~= "boolean" then
            return nil, "unavailable"
        end
        if not data.valid then
            return nil, data.reason == "expired" and "expired" or "invalid"
        end
        return data
    end

    function verifier.Endpoint(url)
        assert(verifier.IsLink(url) and not url:find("#", 1, true), "Expected an HTTPS verification endpoint")
        return function(key)
            local data, reason = send({
                Url = url,
                Method = "POST",
                Headers = { ["Content-Type"] = "application/json", ["Cache-Control"] = "no-store" },
                Body = HttpService:JSONEncode({ key = key }),
            })
            if not data then
                return false, reason
            end
            return true, data.session
        end
    end

    function verifier.WorkInk(linkId)
        local id = tostring(linkId)
        assert(id:match("^[1-9]%d*$"), "Expected a Work.ink link ID")
        return function(key)
            if not key:match("^[%w_%-]+$") then
                return false, "invalid"
            end
            local data, reason = send({
                Url = "https://work.ink/_api/v2/token/isValid/" .. key,
                Method = "GET",
                Headers = { ["Cache-Control"] = "no-store" },
            })
            if not data then
                return false, reason
            end
            local info = data.info
            if type(info) ~= "table" or tostring(info.linkId) ~= id or info.token ~= key then
                return false, "invalid"
            end
            if type(info.expiresAfter) ~= "number" then
                return false, "unavailable"
            end
            if info.expiresAfter <= DateTime.now().UnixTimestampMillis then
                return false, "expired"
            end
            return true
        end
    end

    function verifier.Luarmor(api)
        assert(type(api) == "table" and type(api.check_key) == "function", "Expected a configured Luarmor SDK")
        return function(key)
            local status = api.check_key(key)
            if type(status) ~= "table" then
                return false, "unavailable"
            end
            if status.code == "KEY_VALID" then
                return true
            end
            if status.code == "KEY_EXPIRED" then
                return false, "expired"
            end
            return false, "invalid"
        end
    end

    return table.freeze(verifier)
end
