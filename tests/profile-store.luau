local store = require("../lib/ProfileStore")
local files, folders, writes = {}, {}, 0
local damage = false
local api = {
    isfile = function(path) return files[path] ~= nil end,
    readfile = function(path) return files[path] end,
    isfolder = function(path) return folders[path] end,
    makefolder = function(path) folders[path] = true end,
    delfile = function(path) files[path] = nil end,
    writefile = function(path, value)
        writes += 1
        files[path] = damage and "truncated" or value
        damage = false
    end,
    listfiles = function(path)
        local names = {}
        for file in pairs(files) do
            if file:match("(.+)/[^/]+$") == path then
                table.insert(names, (file:gsub("/", "\\")))
                table.insert(names, file)
            end
        end
        return names
    end,
}
local cache = {}
local function verify(runtime)
    local profiles = store.Open(cache, "test/profiles", runtime)
    local themes = store.Open(cache, "test/profiles/themes", runtime)
    assert(#profiles:List() == 0)
    for _, name in ipairs({"", "..", "../another", "X:\\path", "a/b", "x.json", "  ", "NUL", "COM1", string.rep("a", 97)}) do
        assert(not pcall(profiles.Write, profiles, name, "{}"))
        assert(not pcall(profiles.Read, profiles, name))
        assert(not pcall(profiles.Delete, profiles, name))
    end
    assert(profiles:Write("  Main  ", "v1") == (profiles.Persistent and "disk" or "memory"))
    assert(profiles:Read("Main") == "v1")
    themes:Write("Sky", "v1")
    profiles:Write("Alternate", "v2")
    assert(table.concat(profiles:List(), ",") == "Alternate,Main")
    assert(profiles:Delete("Alternate") and not profiles:Delete("Alternate"))
    assert(#themes:List() == 1)
    if profiles.Persistent then
        assert(folders.test and folders["test/profiles"])
        damage = true
        assert(not pcall(profiles.Write, profiles, "Main", "replacement"))
        assert(profiles:Read("Main") == "v1")
        damage = true
        assert(not pcall(profiles.Write, profiles, "New", "replacement"))
        assert(profiles:Read("New") == nil)
    end
    assert(profiles:Delete("Main") and themes:Delete("Sky"))
    assert(#profiles:List() == 0)
end
verify(function() return nil end)
assert(writes == 0)
verify(function(key) return api[key] end)
assert(writes == 6)
print("Profile storage checks passed")
