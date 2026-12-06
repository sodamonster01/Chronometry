local _, CD = ...
local Core = CD.Core

CD.Goals = {}
local Goals = CD.Goals

local MAX_GOALS = 200
local MAX_TEXT_LEN = 180

local function normalizeScope(scope)
    if type(scope) == "string" and scope:upper() == "ACCOUNT" then
        return "ACCOUNT"
    end
    return "CHAR"
end

local function ensureStore()
    if not CD.db then return nil end
    if type(CD.db.goals) ~= "table" then
        CD.db.goals = { nextId = 1, account = {}, chars = {} }
    end
    local g = CD.db.goals
    if type(g.nextId) ~= "number" or g.nextId < 1 then g.nextId = 1 end
    if type(g.account) ~= "table" then g.account = {} end
    if type(g.chars) ~= "table" then g.chars = {} end
    return g
end

local function getListTable(scope, create)
    local store = ensureStore()
    if not store then return nil end
    if normalizeScope(scope) == "ACCOUNT" then
        return store.account
    end
    local key = CD.charKey or (Core and Core.GetPlayerKey and Core.GetPlayerKey())
    if not key then return nil end
    local list = store.chars[key]
    if type(list) ~= "table" then
        if not create then return nil end
        list = {}
        store.chars[key] = list
    end
    return list
end

function Goals.GetList(scope)
    return getListTable(scope, false) or {}
end

function Goals.GetCounts(scope)
    local list = Goals.GetList(scope)
    local openCnt, doneCnt = 0, 0
    for _, item in ipairs(list) do
        if type(item) == "table" then
            if item.done then
                doneCnt = doneCnt + 1
            else
                openCnt = openCnt + 1
            end
        end
    end
    return openCnt, doneCnt, openCnt + doneCnt
end

function Goals.Add(text, scope)
    if type(text) ~= "string" then return nil end
    local trimmed = text:match("^%s*(.-)%s*$")
    if not trimmed or trimmed == "" then return nil end
    if #trimmed > MAX_TEXT_LEN then
        trimmed = trimmed:sub(1, MAX_TEXT_LEN)
    end
    local store = ensureStore()
    local list = getListTable(scope, true)
    if not store or not list then return nil end
    while #list >= MAX_GOALS do
        table.remove(list, 1)
    end
    local item = {
        id = store.nextId,
        text = trimmed,
        done = false,
        createdAt = time(),
        completedAt = nil,
    }
    store.nextId = store.nextId + 1
    table.insert(list, item)
    if CD.Notify then CD.Notify("DATA_UPDATED") end
    return item
end

function Goals.Toggle(id, scope)
    local list = getListTable(scope, false)
    if not list then return nil end
    for _, item in ipairs(list) do
        if type(item) == "table" and item.id == id then
            item.done = not item.done
            item.completedAt = item.done and time() or nil
            if CD.Notify then CD.Notify("DATA_UPDATED") end
            return item
        end
    end
    return nil
end

function Goals.Delete(id, scope)
    local list = getListTable(scope, false)
    if not list then return false end
    for i, item in ipairs(list) do
        if type(item) == "table" and item.id == id then
            table.remove(list, i)
            if CD.Notify then CD.Notify("DATA_UPDATED") end
            return true
        end
    end
    return false
end

function Goals.ClearCompleted(scope)
    local list = getListTable(scope, false)
    if not list then return 0 end
    local removed = 0
    for i = #list, 1, -1 do
        local item = list[i]
        if type(item) == "table" and item.done then
            table.remove(list, i)
            removed = removed + 1
        end
    end
    if removed > 0 and CD.Notify then CD.Notify("DATA_UPDATED") end
    return removed
end
