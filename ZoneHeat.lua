local _, CD = ...
local Core = CD.Core

CD.ZoneHeat = {}
local ZoneHeat = CD.ZoneHeat
local continents = { [1414] = true, [1415] = true }
local heatColors = {
    { 0.35, 1, 0.35 },
    { 1, 0.65, 0.1 },
    { 1, 0.15, 0.1 },
}
local provider, map, layer, legend, timer
local shapes = {}
local needsRefresh = false
local apiError, snapshot

local function mapCall(name, ...)
    local result = { pcall(C_Map[name], ...) }
    if not result[1] then
        apiError = name .. ": " .. tostring(result[2])
        return nil
    end
    return unpack(result, 2, 9)
end

local function inCombat()
    return InCombatLockdown and InCombatLockdown()
end

local function stopTimer()
    if timer then
        timer:Cancel()
        timer = nil
    end
end

local function startTimer()
    if not timer and C_Timer and C_Timer.NewTicker then
        timer = C_Timer.NewTicker(5, function()
            if provider then provider:RefreshAllData() end
        end)
    end
end

local function clearOverlay()
    if layer then layer:Hide() end
    if legend then legend:Hide() end
end

local function getShape(mapID, info)
    local artID = C_Map.GetMapArtID and mapCall("GetMapArtID", mapID) or mapID
    if apiError then return nil, apiError end
    local cacheKey = tostring(mapID) .. ":" .. tostring(artID) .. ":" .. tostring(info.mapID)
    local cached = shapes[cacheKey]
    if cached and cached.shape then return cached.shape end
    if cached and GetTime and GetTime() - cached.checkedAt < 30 then return nil, cached.reason end

    local minX, maxX, minY, maxY = mapCall("GetMapRectOnMap", info.mapID, mapID)
    if apiError then return nil, apiError end
    local reason = "no continent rectangle"
    if type(minX) == "number" and type(maxX) == "number"
        and type(minY) == "number" and type(maxY) == "number"
        and maxX > minX and maxY > minY then
        reason = "no exact zone hit in sampled rectangle"
        -- Only accept a highlight where Blizzard identifies the sampled point as this zone.
        for y = 1, 7 do
            for x = 1, 7 do
                local px = minX + (maxX - minX) * (x / 8)
                local py = minY + (maxY - minY) * (y / 8)
                if px >= 0 and px <= 1 and py >= 0 and py <= 1 then
                    local at = mapCall("GetMapInfoAtPosition", mapID, px, py)
                    if apiError then return nil, apiError end
                    if at and at.mapID == info.mapID then
                        reason = "no usable highlight at sampled zone points"
                        local file, atlas, tx, ty, width, height, left, top =
                            mapCall("GetMapHighlightInfoAtPosition", mapID, px, py)
                        if apiError then return nil, apiError end
                        atlas = (type(atlas) == "string" and atlas ~= "") and atlas or nil
                        if ((type(file) == "number" and file > 0) or atlas)
                            and type(tx) == "number" and type(ty) == "number"
                            and type(width) == "number" and width > 0
                            and type(height) == "number" and height > 0
                            and type(left) == "number" and type(top) == "number" then
                            local shape = { file = file, atlas = atlas, tx = tx, ty = ty,
                                width = width, height = height, left = left, top = top }
                            shapes[cacheKey] = { shape = shape }
                            return shape
                        end
                    end
                end
            end
        end
    end
    shapes[cacheKey] = { checkedAt = GetTime and GetTime() or 0, reason = reason }
    return nil, reason
end

local function onRowEnter(self)
    local entry = self.entry
    if not entry then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(entry.name, 1, 1, 1)
    GameTooltip:AddDoubleLine("Recorded total", Core.FormatDuration(entry.total), 1, 1, 1, 0.2, 0.85, 0.56)
    GameTooltip:AddLine("Shared Chronicle ledger: active + transit + town time.", 0.8, 0.85, 0.9, true)
    GameTooltip:AddLine("Color compares recorded zone totals on this continent, not positions within a zone.", 0.8, 0.85, 0.9, true)
    GameTooltip:Show()
end

local function buildFrames()
    if layer then return end
    local canvas = map:GetCanvas()
    layer = CreateFrame("Frame", nil, canvas)
    layer:SetAllPoints(canvas)
    layer:EnableMouse(false)
    local levels = map.GetPinFrameLevelsManager and map:GetPinFrameLevelsManager()
    if levels and levels.GetValidFrameLevel then
        layer:SetFrameLevel(math.max(0, levels:GetValidFrameLevel("PIN_FRAME_LEVEL_MAP_HIGHLIGHT") - 1))
    end
    layer.textures = {}

    legend = CreateFrame("Frame", nil, map, "BackdropTemplate")
    legend:SetSize(250, 204)
    legend:SetPoint("BOTTOMLEFT", map, "BOTTOMLEFT", 12, 38)
    legend:SetFrameStrata("DIALOG")
    legend:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
    legend:SetBackdropColor(0.04, 0.06, 0.09, 0.95)
    legend:SetBackdropBorderColor(0.2, 0.85, 0.56, 1)

    local title = legend:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    title:SetPoint("TOPLEFT", 8, -8)
    title:SetText("CHRONICLE ZONE TIME")
    local description = legend:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    description:SetPoint("TOPLEFT", 8, -24)
    description:SetWidth(232)
    description:SetJustifyH("LEFT")
    description:SetText("Low green | Mid amber | High red\n<= 1/3 | <= 2/3 | > 2/3 of maximum\nNo glow: unrecorded or unavailable.")
    legend.status = legend:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    legend.status:SetPoint("TOPLEFT", 8, -68)
    legend.status:SetWidth(232)
    legend.status:SetJustifyH("LEFT")
    local scroll = CreateFrame("ScrollFrame", nil, legend, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 8, -88)
    scroll:SetPoint("BOTTOMRIGHT", -28, 8)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(210, 1)
    scroll:SetScrollChild(content)
    legend.content = content
    legend.rows = {}
end

local function refresh()
    if not map or not CD.settings or not CD.settings.showZoneHeat
        or not map:IsShown() or not continents[map:GetMapID()] then
        snapshot = nil
        stopTimer()
        clearOverlay()
        return
    end
    if inCombat() then
        snapshot = { message = "Deferred until combat ends." }
        needsRefresh = true
        stopTimer()
        clearOverlay()
        return
    end
    needsRefresh = false
    if not C_Map or not C_Map.GetMapChildrenInfo or not C_Map.GetMapRectOnMap
        or not C_Map.GetMapInfoAtPosition or not C_Map.GetMapHighlightInfoAtPosition then
        snapshot = { message = "Required map APIs are missing." }
        stopTimer()
        clearOverlay()
        return
    end
    local canvas = map:GetCanvas()
    if not canvas then
        snapshot = { message = "World Map canvas is unavailable." }
        clearOverlay()
        startTimer()
        return
    end
    buildFrames()
    local mapID = map:GetMapID()
    apiError = nil
    local children = mapCall("GetMapChildrenInfo", mapID, nil, true)
    if not children and not apiError then apiError = "GetMapChildrenInfo returned no data." end
    children = children or {}
    local byName = {}
    for _, info in ipairs(children) do
        if type(info.name) == "string" and info.name ~= "" and info.mapID then
            local key = info.name:lower()
            byName[key] = byName[key] == nil and info or false
        end
    end
    local entries, skipped, maxTotal, recorded, matched, ambiguous = {}, 0, 0, 0, 0, 0
    local examples, unmatched = {}, {}
    for name, rec in pairs((CD.db and CD.db.zoneTime) or {}) do
        if type(name) == "string" and type(rec) == "table" and type(rec.total) == "number" and rec.total > 0 then
            recorded = recorded + 1
            local info = byName[name:lower()]
            if info then
                matched = matched + 1
                local shape, reason = getShape(mapID, info)
                if shape then
                    entries[#entries + 1] = { name = name, mapID = info.mapID, total = rec.total, shape = shape }
                    maxTotal = math.max(maxTotal, rec.total)
                else
                    skipped = skipped + 1
                    if #examples < 3 then examples[#examples + 1] = name .. " (#" .. info.mapID .. "): " .. reason end
                end
            elseif info == false then
                ambiguous = ambiguous + 1
                if #unmatched < 3 then unmatched[#unmatched + 1] = name .. " (ambiguous map name)" end
            elseif #unmatched < 3 then
                unmatched[#unmatched + 1] = name
            end
            if apiError then break end
        end
    end
    if apiError then entries = {} end
    table.sort(entries, function(a, b)
        if a.total ~= b.total then return a.total > b.total end
        return a.name < b.name
    end)

    for _, texture in ipairs(layer.textures) do texture:Hide() end
    for _, row in ipairs(legend.rows) do row:Hide() end
    local width, height = canvas:GetWidth(), canvas:GetHeight()
    if type(width) ~= "number" or type(height) ~= "number" or width <= 0 or height <= 0 then
        snapshot = { message = "World Map canvas has no size yet." }
        clearOverlay()
        needsRefresh = true
        startTimer()
        return
    end
    for i, entry in ipairs(entries) do
        local texture = layer.textures[i]
        if not texture then
            texture = layer:CreateTexture(nil, "ARTWORK")
            layer.textures[i] = texture
        end
        local shape = entry.shape
        texture:ClearAllPoints()
        texture:SetTexCoord(0, shape.tx, 0, shape.ty)
        if shape.atlas then
            texture:SetAtlas(shape.atlas, true, "TRILINEAR")
            texture:SetPoint("CENTER", layer, "CENTER",
                ((shape.left + 0.5 * shape.width) - 0.5) * width,
                -((shape.top + 0.5 * shape.height) - 0.5) * height)
        else
            texture:SetTexture(shape.file, nil, nil, "TRILINEAR")
            texture:SetSize(shape.width * width, shape.height * height)
            texture:SetPoint("TOPLEFT", layer, "TOPLEFT", shape.left * width, -shape.top * height)
        end
        -- Blizzard's map highlight template uses additive blending for these textures.
        texture:SetBlendMode("ADD")
        texture:SetDesaturated(true)
        local ratio = entry.total / maxTotal
        local color = heatColors[ratio <= 1 / 3 and 1 or (ratio <= 2 / 3 and 2 or 3)]
        texture:SetVertexColor(color[1], color[2], color[3], 0.45)
        texture:Show()

        local row = legend.rows[i]
        if not row then
            row = CreateFrame("Button", nil, legend.content)
            row:SetSize(210, 18)
            row.label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            row.label:SetPoint("TOPLEFT", 12, 0)
            row.label:SetPoint("BOTTOMRIGHT", 0, 0)
            row.label:SetJustifyH("LEFT")
            row.swatch = row:CreateTexture(nil, "ARTWORK")
            row.swatch:SetSize(8, 8)
            row.swatch:SetPoint("LEFT", 0, 0)
            row.swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
            row:SetScript("OnEnter", onRowEnter)
            row:SetScript("OnLeave", function() GameTooltip:Hide() end)
            legend.rows[i] = row
        end
        row:SetPoint("TOPLEFT", legend.content, "TOPLEFT", 0, -(i - 1) * 18)
        row.entry = entry
        row.swatch:SetVertexColor(color[1], color[2], color[3], 1)
        row.label:SetText(entry.name .. "  " .. Core.FormatDuration(entry.total, true))
        row:Show()
    end
    legend.content:SetHeight(math.max(1, #entries * 18))
    legend.status:SetText(apiError and "Map data unavailable; /chron zonemap status."
        or (skipped > 0 and (skipped .. " recorded zone(s) lack a verified shape.")
        or (#entries == 0 and "No drawable recorded zones on this map." or "Hover a zone below for its recorded time."))
        )
    snapshot = {
        mapID = mapID, recorded = recorded, children = #children, matched = matched,
        ambiguous = ambiguous, skipped = skipped, shown = #entries, examples = examples, unmatched = unmatched,
        sample = entries[1], message = apiError,
    }
    layer:Show()
    legend:Show()
    startTimer()
end

local function initialize()
    if provider or not WorldMapFrame then return end
    map = WorldMapFrame
    if not MapCanvasDataProviderMixin or not CreateFromMixins or not map.AddDataProvider or not map.GetCanvas then return end
    if inCombat() then needsRefresh = true; return end
    provider = CreateFromMixins(MapCanvasDataProviderMixin)
    function provider:RefreshAllData() refresh() end
    function provider:OnMapChanged() refresh() end
    function provider:OnCanvasSizeChanged() refresh() end
    function provider:OnShow() refresh() end
    function provider:OnHide() stopTimer(); clearOverlay() end
    map:AddDataProvider(provider)
    refresh()
end

function ZoneHeat.Status()
    local enabled = CD.settings and CD.settings.showZoneHeat == true
    local currentMap = WorldMapFrame
    local visible = currentMap and currentMap.IsShown and currentMap:IsShown()
    local mapID = currentMap and currentMap.GetMapID and currentMap:GetMapID()
    local total = 0
    for _, rec in pairs((CD.db and CD.db.zoneTime) or {}) do
        if type(rec) == "table" and type(rec.total) == "number" and rec.total > 0 then total = total + 1 end
    end
    print("|cff34d399[Chronometry]|r Zone map " .. (enabled and "enabled" or "disabled")
        .. "; World Map " .. (visible and "open" or "closed") .. "; map ID " .. tostring(mapID or "unknown")
        .. "; provider " .. (provider and "attached" or "not attached") .. "; ledger zones " .. total .. ".")
    if not enabled then return end
    if not currentMap then
        print("  World Map is not loaded. Open it, select a continent, and run /chron zonemap status.")
    elseif not provider then
        print("  World Map provider is not attached" .. (inCombat() and " (waiting for combat to end)." or "; map canvas support may be unavailable."))
    elseif not visible then
        print("  Open the World Map and select Kalimdor or Eastern Kingdoms, then run /chron zonemap status.")
    elseif not continents[mapID] then
        print("  This map is not supported (expected Kalimdor 1414 or Eastern Kingdoms 1415).")
    elseif not snapshot then
        print("  No render has completed for this map yet.")
    elseif snapshot.message then
        print("  Zone map unavailable: " .. snapshot.message)
    else
        print(string.format("  Child maps %d; matched ledger zones %d; ambiguous names %d; missing shapes %d; drawn %d.",
            snapshot.children, snapshot.matched, snapshot.ambiguous, snapshot.skipped, snapshot.shown))
        if snapshot.sample then
            local sample = snapshot.sample
            local shape = sample.shape
            print(string.format("  Sample %s (#%s): %s; tex %.3f,%.3f; rect %.3f,%.3f %.3fx%.3f; blend ADD.",
                sample.name, tostring(sample.mapID), shape.atlas and ("atlas " .. shape.atlas) or ("file " .. tostring(shape.file)),
                shape.tx, shape.ty, shape.left, shape.top, shape.width, shape.height))
        end
        if snapshot.shown == 0 then
            print("  No zone was drawn. Unmatched ledger entries may be on other maps or have different names.")
        end
        for _, example in ipairs(snapshot.examples) do print("  " .. example) end
        if snapshot.shown == 0 then
            for _, example in ipairs(snapshot.unmatched) do print("  Unmatched ledger name: " .. example) end
        end
    end
    if visible then
        local canvas = currentMap.GetCanvas and currentMap:GetCanvas()
        print("  Canvas " .. (canvas and (tostring(canvas:GetWidth()) .. "x" .. tostring(canvas:GetHeight())) or "unavailable")
            .. "; heat layer " .. (layer and layer:IsShown() and "shown" or "hidden")
            .. "; legend " .. (legend and legend:IsShown() and "shown" or "hidden") .. ".")
        if layer then
            print("  Heat layer effective visibility " .. (layer:IsVisible() and "yes" or "no")
                .. ", strata " .. tostring(layer:GetFrameStrata()) .. ", level " .. tostring(layer:GetFrameLevel())
                .. "; legend effective visibility " .. (legend and legend:IsVisible() and "yes" or "no") .. ".")
        end
        print("  APIs children/rect/zone/highlight: "
            .. (C_Map and C_Map.GetMapChildrenInfo and "yes" or "no") .. "/"
            .. (C_Map and C_Map.GetMapRectOnMap and "yes" or "no") .. "/"
            .. (C_Map and C_Map.GetMapInfoAtPosition and "yes" or "no") .. "/"
            .. (C_Map and C_Map.GetMapHighlightInfoAtPosition and "yes" or "no") .. ".")
        if _G.VigilanceMapOverlay then
            print("  Vigilance map overlay " .. (_G.VigilanceMapOverlay:IsShown() and "shown" or "hidden")
                .. "; frame level " .. tostring(_G.VigilanceMapOverlay:GetFrameLevel())
                .. "; Chronicle heat level " .. tostring(layer and layer:GetFrameLevel() or "unavailable") .. ".")
        else
            print("  Vigilance map overlay frame not present.")
        end
    end
end

function ZoneHeat.Toggle()
    if not CD.settings then return end
    CD.settings.showZoneHeat = not CD.settings.showZoneHeat
    if not CD.settings.showZoneHeat then
        needsRefresh = false
        stopTimer()
        clearOverlay()
    else
        initialize()
        refresh()
    end
    ZoneHeat.Status()
    if not inCombat() and CD.UI and CD.UI.Refresh then CD.UI.Refresh() end
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" and name == "Blizzard_WorldMap" then
        initialize()
    elseif event == "PLAYER_REGEN_ENABLED" and needsRefresh then
        initialize()
        refresh()
    end
end)

CD.Subscribe(function(event)
    if event == "DB_READY" then
        if type(CD.settings.showZoneHeat) ~= "boolean" then CD.settings.showZoneHeat = false end
        initialize()
    end
end)
