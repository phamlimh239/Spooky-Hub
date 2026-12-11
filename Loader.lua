if _G.Spooky_Fetching then return end
_G.Spooky_Fetching = true

local GITHUB_USER = "phamlimh239"
local GITHUB_REPO = "Spooky-Hub"
local BRANCH      = "main"
local SCRIPT_URL  = string.format("https://raw.githubusercontent.com/%s/%s/%s/Main.lua", GITHUB_USER, GITHUB_REPO, BRANCH)

local ok, response = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

_G.Spooky_Fetching = false

if not ok or type(response) ~= "string" or response == "" or string.find(response, "404: Not Found", 1, true) then
    warn("[Spooky Loader] Khong the tai Main.lua tu: " .. SCRIPT_URL)
    return
end

local fn, compileErr = loadstring(response)
if not fn then
    warn("[Spooky Loader] Loi cu phap Luau: " .. tostring(compileErr))
    return
end

task.spawn(fn)
