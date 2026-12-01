-- cyberslop_ui.lua  (Cyberslop UI 1.0.1, 2026-11-28; one identical copy per mod folder)
-- The Cyberslop Shard Log look for any CET window: Shard Log's window palette, cut-corner cards and chips drawn on
-- the window draw list, uppercase cyan labels, red search hints.
-- 1.0.1: U.pushColors() / U.popColors(n): Shard Log colours only (no spacing, no widgets), so a window keeps its
--        own layout. Used that way by Cyberslop Backpack 1.3.1.
--
--   local n = UI.pushColors()  ... ImGui.Begin ... ImGui.End ...  UI.popColors(n)
--
--   local UI = require("cyberslop_ui")
--   local nCol, nVar = UI.push()          -- before ImGui.Begin
--   ... UI.chip / UI.button / UI.header / UI.section / UI.search / UI.cardBg ...
--   UI.pop(nCol, nVar)                    -- after ImGui.End
-- Every widget draws with ImGui.InvisibleButton + ImDrawList calls only (all used by Shard Log on CET 1.38.1).

local U = { version = "1.0.1" }

-- draw-list colours (ImU32 = 0xAABBGGRR), Shard Log / Quest Picker palette
local function abgr(r, g, b, a)
    return math.floor((a or 1) * 255 + 0.5) * 16777216 + b * 65536 + g * 256 + r
end
U.abgr = abgr
local K = {
    rowBg = abgr(24, 18, 16, 0.92), rowBgHov = abgr(36, 27, 24, 0.95),
    rowLine = abgr(86, 66, 56, 0.9), rowLineHov = abgr(136, 108, 90, 1),
    newBg = abgr(40, 33, 14, 0.94), newLine = abgr(200, 168, 50, 0.9),
    sel = abgr(94, 246, 255, 0.85),
    title = abgr(98, 226, 240, 1), titleHov = abgr(150, 252, 255, 1), titleNew = abgr(252, 236, 160, 1),
    sub = abgr(150, 144, 136, 1), subHov = abgr(206, 200, 192, 1), dim = abgr(110, 104, 98, 1),
    ago = abgr(198, 236, 244, 1),
    yellow = abgr(250, 212, 30, 1), ink = abgr(26, 16, 6, 1),
    red = abgr(255, 78, 72, 1), redDim = abgr(168, 44, 38, 1), cyan = abgr(94, 246, 255, 1),
    cyanDim = abgr(94, 246, 255, 0.55), green = abgr(110, 232, 140, 1), grey = abgr(178, 172, 164, 1),
    chipBg = abgr(30, 13, 12, 0.92), chipLine = abgr(100, 38, 34, 0.95),
    chipBgOn = abgr(8, 40, 44, 0.94), chipLineOn = abgr(94, 246, 255, 1),
    btnBg = abgr(14, 44, 48, 0.92), btnBgHov = abgr(24, 72, 78, 0.96), btnBgAct = abgr(38, 102, 110, 1),
    btnLine = abgr(52, 130, 140, 0.9), btnText = abgr(196, 248, 255, 1),
    dangerBg = abgr(70, 16, 14, 0.94), dangerBgHov = abgr(110, 24, 21, 0.97), dangerLine = abgr(255, 78, 72, 0.95),
    offBg = abgr(22, 18, 17, 0.8), offLine = abgr(60, 52, 48, 0.8), offText = abgr(110, 104, 98, 1),
    rule = abgr(112, 36, 32, 0.7),
}
U.K = K
U.CUT = 9
U.TITLE_SCALE = 1.08

-- window palette (ImGui style colours, 0-255): Shard Log's PAL
local PAL = {
    { "Text", 215, 210, 200, 1 }, { "TextDisabled", 128, 116, 106, 1 },
    { "WindowBg", 13, 10, 9, 0.85 }, { "ChildBg", 0, 0, 0, 0 }, { "PopupBg", 16, 11, 10, 0.97 },
    { "Border", 112, 36, 32, 0.85 }, { "BorderShadow", 0, 0, 0, 0 },
    { "TitleBg", 28, 10, 9, 0.95 }, { "TitleBgActive", 96, 18, 16, 0.97 }, { "TitleBgCollapsed", 28, 10, 9, 0.8 },
    { "FrameBg", 22, 8, 8, 0.92 }, { "FrameBgHovered", 44, 14, 13, 0.95 }, { "FrameBgActive", 62, 18, 16, 1 },
    { "ScrollbarBg", 52, 12, 12, 0.55 }, { "ScrollbarGrab", 255, 75, 70, 0.95 },
    { "ScrollbarGrabHovered", 255, 112, 102, 1 }, { "ScrollbarGrabActive", 255, 140, 126, 1 },
    { "Button", 14, 44, 48, 0.92 }, { "ButtonHovered", 24, 72, 78, 0.96 }, { "ButtonActive", 38, 102, 110, 1 },
    { "Header", 14, 44, 48, 0.92 }, { "HeaderHovered", 24, 72, 78, 0.96 }, { "HeaderActive", 38, 102, 110, 1 },
    { "Separator", 112, 36, 32, 0.7 }, { "CheckMark", 94, 246, 255, 1 },
    { "SliderGrab", 94, 246, 255, 0.8 }, { "SliderGrabActive", 150, 252, 255, 1 },
    { "Tab", 30, 13, 12, 0.92 }, { "TabHovered", 24, 72, 78, 0.96 }, { "TabSelected", 8, 40, 44, 0.94 },
    { "ResizeGrip", 255, 75, 70, 0.25 }, { "ResizeGripHovered", 255, 75, 70, 0.6 },
    { "ResizeGripActive", 255, 75, 70, 0.9 }, { "TextSelectedBg", 94, 246, 255, 0.3 },
}
local palFlat = nil

-- Push the palette + Shard Log's spacing; returns the counts for U.pop.
function U.push()
    if not palFlat then
        palFlat = {}
        local cols = ImGuiCol
        for _, e in ipairs(PAL) do
            local idx = cols and cols[e[1]]
            if idx then
                palFlat[#palFlat + 1] = idx
                palFlat[#palFlat + 1] = e[2] / 255
                palFlat[#palFlat + 1] = e[3] / 255
                palFlat[#palFlat + 1] = e[4] / 255
                palFlat[#palFlat + 1] = e[5]
            end
        end
    end
    for i = 1, #palFlat, 5 do
        ImGui.PushStyleColor(palFlat[i], palFlat[i + 1], palFlat[i + 2], palFlat[i + 3], palFlat[i + 4])
    end
    ImGui.PushStyleVar(ImGuiStyleVar.ScrollbarSize, 6)
    ImGui.PushStyleVar(ImGuiStyleVar.WindowPadding, 12, 10)
    ImGui.PushStyleVar(ImGuiStyleVar.ItemSpacing, 6, 6)
    return #palFlat / 5, 3
end

function U.pop(nCol, nVar)
    if nVar and nVar > 0 then ImGui.PopStyleVar(nVar) end
    if nCol and nCol > 0 then ImGui.PopStyleColor(nCol) end
end

-- 1.0.1: colours only (the window keeps its own sizes, padding and widgets); returns the count for U.popColors
function U.pushColors()
    local n = U.push()
    ImGui.PopStyleVar(3)   -- undo push()'s spacing again (pushed and popped before any widget, so no effect)
    return n
end

function U.popColors(n)
    if n and n > 0 then ImGui.PopStyleColor(n) end
end

-- ---------------------------------------------------------------- shapes

function U.cutFill(dl, x1, y1, x2, y2, c, col)
    ImGui.ImDrawListAddRectFilled(dl, x1, y1, x2, y2 - c, col)
    ImGui.ImDrawListAddRectFilled(dl, x1, y2 - c, x2 - c, y2, col)
    ImGui.ImDrawListAddTriangleFilled(dl, x2 - c, y2 - c, x2, y2 - c, x2 - c, y2, col)
end

function U.cutLine(dl, x1, y1, x2, y2, c, col, th)
    x1, y1, x2, y2 = x1 + 0.5, y1 + 0.5, x2 - 0.5, y2 - 0.5
    ImGui.ImDrawListAddLine(dl, x1, y1, x2, y1, col, th)
    ImGui.ImDrawListAddLine(dl, x2, y1, x2, y2 - c, col, th)
    ImGui.ImDrawListAddLine(dl, x2, y2 - c, x2 - c, y2, col, th)
    ImGui.ImDrawListAddLine(dl, x2 - c, y2, x1, y2, col, th)
    ImGui.ImDrawListAddLine(dl, x1, y2, x1, y1, col, th)
end

-- card background (Shard Log row): fill + outline, cyan inner line when selected
function U.cardBg(dl, x1, y1, x2, y2, hov, mode, selected)
    local bg, line = hov and K.rowBgHov or K.rowBg, hov and K.rowLineHov or K.rowLine
    if mode == "new" then bg, line = K.newBg, K.newLine end
    U.cutFill(dl, x1, y1, x2, y2, U.CUT, bg)
    U.cutLine(dl, x1, y1, x2, y2, U.CUT, line, 1)
    if selected then U.cutLine(dl, x1 + 2, y1 + 2, x2 - 2, y2 - 2, U.CUT - 1, K.sel, 1) end
end

-- small filled tag ("NEW", "FAV"): returns its width
function U.tag(dl, xRight, y, text, bg, ink)
    local tw = ImGui.CalcTextSize(text)
    local lineH = ImGui.GetTextLineHeight()
    local bx = xRight - tw - 10
    U.cutFill(dl, bx, y - 2, xRight, y + lineH + 2, 4, bg or K.yellow)
    ImGui.ImDrawListAddText(dl, bx + 5, y, ink or K.ink, text)
    return tw + 10
end

-- ---------------------------------------------------------------- text helpers

local upperCache = {}
local function upper(s)
    local u = upperCache[s]
    if not u then
        u = string.upper(s)
        upperCache[s] = u
    end
    return u
end
U.upper = upper

-- "Text##id" -> "Text", "##id"
local function splitLabel(label)
    local i = label:find("##", 1, true)
    if not i then return label, "##" .. label end
    return label:sub(1, i - 1), label:sub(i)
end
U.splitLabel = splitLabel

function U.chipHeight() return math.floor(ImGui.GetTextLineHeight() + 14) end
function U.btnHeight() return math.floor(ImGui.GetTextLineHeight() + 10) end

-- keep a widget of width w on this line when it fits, else start a new line (call before the widget)
function U.flow(first, w)
    if first then return end
    ImGui.SameLine(0, 6)
    local avail = ImGui.GetContentRegionAvail()
    if (tonumber(avail) or 0) < w then ImGui.NewLine() end
end

-- ---------------------------------------------------------------- widgets

-- tab chip (Shard Log ALL / NEW / ENCRYPTED): returns clicked, width
function U.chip(label, on, col, w, h)
    local text, id = splitLabel(label)
    text = upper(text)
    local lineH = ImGui.GetTextLineHeight()
    h = h or U.chipHeight()
    w = w or (ImGui.CalcTextSize(text) + 22)
    local dl = ImGui.GetWindowDrawList()
    local x, y = ImGui.GetCursorScreenPos()
    local clicked = ImGui.InvisibleButton(id, w, h) == true
    local hov = ImGui.IsItemHovered()
    U.cutFill(dl, x, y, x + w, y + h, 6, on and K.chipBgOn or K.chipBg)
    U.cutLine(dl, x, y, x + w, y + h, 6, on and K.chipLineOn or (hov and K.rowLineHov or K.chipLine), on and 1.5 or 1)
    ImGui.ImDrawListAddText(dl, x + 11, y + (h - lineH) * 0.5, col or K.cyan, text)
    return clicked, w
end

-- push button (Shard Log NEWEST / PLAY AUDIO): uppercase centred label. opts: danger, off (drawn dim, never clicks),
-- on (cyan outline), left (left-aligned label). w nil = fit the text. Returns clicked.
function U.button(label, w, h, opts)
    local text, id = splitLabel(label)
    text = upper(text)
    local lineH = ImGui.GetTextLineHeight()
    local tw = ImGui.CalcTextSize(text)
    h = h or U.btnHeight()
    if not w or w <= 0 then
        local avail = tonumber((ImGui.GetContentRegionAvail())) or 0
        w = (w and w < 0) and (avail + w) or (tw + 22)
    end
    local dl = ImGui.GetWindowDrawList()
    local x, y = ImGui.GetCursorScreenPos()
    local clicked = ImGui.InvisibleButton(id, w, h) == true
    local hov = ImGui.IsItemHovered()
    local act = hov and ImGui.IsItemActive()
    local bg, line, ink = K.btnBg, K.btnLine, K.btnText
    if opts and opts.off then
        bg, line, ink = K.offBg, K.offLine, K.offText
        clicked = false
    elseif opts and opts.danger then
        bg, line, ink = hov and K.dangerBgHov or K.dangerBg, K.dangerLine, abgr(255, 210, 204, 1)
    else
        if act then bg = K.btnBgAct elseif hov then bg = K.btnBgHov end
        if hov or (opts and opts.on) then line = K.chipLineOn end
    end
    U.cutFill(dl, x, y, x + w, y + h, 6, bg)
    U.cutLine(dl, x, y, x + w, y + h, 6, line, (opts and opts.on) and 1.5 or 1)
    local tx = (opts and opts.left) and (x + 10) or (x + math.max(6, (w - tw) * 0.5))
    ImGui.PushClipRect(x + 4, y, x + w - 4, y + h, true)
    ImGui.ImDrawListAddText(dl, tx, y + (h - lineH) * 0.5, ink, text)
    ImGui.PopClipRect()
    return clicked
end

-- collapsible section bar, full width: triangle + uppercase title (+ grey count). Returns the new open state.
-- col = title colour (default cyan). The caller keeps the state.
function U.header(label, open, col, count)
    local text, id = splitLabel(label)
    text = upper(text)
    local lineH = ImGui.GetTextLineHeight()
    local h = math.floor(lineH + 12)
    local w = tonumber((ImGui.GetContentRegionAvail())) or 200
    local dl = ImGui.GetWindowDrawList()
    local x, y = ImGui.GetCursorScreenPos()
    local clicked = ImGui.InvisibleButton(id, w, h) == true
    local hov = ImGui.IsItemHovered()
    U.cutFill(dl, x, y, x + w, y + h, 6, hov and K.chipBgOn or K.chipBg)
    U.cutLine(dl, x, y, x + w, y + h, 6, hov and K.chipLineOn or K.chipLine, 1)
    local cx, cy, s = x + 14, y + h * 0.5, lineH * 0.28
    local tc = col or K.cyan
    if open then
        ImGui.ImDrawListAddTriangleFilled(dl, cx - s, cy - s * 0.6, cx + s, cy - s * 0.6, cx, cy + s * 0.8, tc)
    else
        ImGui.ImDrawListAddTriangleFilled(dl, cx - s * 0.6, cy - s, cx + s * 0.8, cy, cx - s * 0.6, cy + s, tc)
    end
    local ty = y + (h - lineH) * 0.5
    ImGui.ImDrawListAddText(dl, x + 28, ty, tc, text)
    if count then
        local tw = ImGui.CalcTextSize(text)
        ImGui.ImDrawListAddText(dl, x + 28 + tw + 10, ty, K.sub, tostring(count))
    end
    if clicked then return not open end
    return open
end

-- section title without a fold: thin red rule with an uppercase label on it
function U.section(title, col)
    local text = upper(title)
    local lineH = ImGui.GetTextLineHeight()
    local w = tonumber((ImGui.GetContentRegionAvail())) or 200
    local dl = ImGui.GetWindowDrawList()
    local x, y = ImGui.GetCursorScreenPos()
    ImGui.Dummy(w, lineH + 4)
    local tw = ImGui.CalcTextSize(text)
    local my = y + (lineH + 4) * 0.5
    ImGui.ImDrawListAddLine(dl, x, my, x + 6, my, K.rule, 1)
    ImGui.ImDrawListAddText(dl, x + 10, y + 2, col or K.red, text)
    ImGui.ImDrawListAddLine(dl, x + tw + 18, my, x + w, my, K.rule, 1)
end

-- thin red rule (replaces ImGui.Separator)
function U.rule()
    local w = tonumber((ImGui.GetContentRegionAvail())) or 200
    local dl = ImGui.GetWindowDrawList()
    local x, y = ImGui.GetCursorScreenPos()
    ImGui.Dummy(w, 5)
    ImGui.ImDrawListAddLine(dl, x, y + 2, x + w, y + 2, K.rule, 1)
end

-- search box with the red uppercase hint (Shard Log). Returns text, changed.
function U.search(id, hint, text, w, maxLen)
    local lineH = ImGui.GetTextLineHeight()
    ImGui.PushStyleVar(ImGuiStyleVar.FramePadding, 8, (U.chipHeight() - lineH) * 0.5)
    ImGui.SetNextItemWidth(w or -1)
    ImGui.PushStyleColor(ImGuiCol.TextDisabled, 0.66, 0.17, 0.15, 1)
    local out, changed = ImGui.InputTextWithHint(id, upper(hint), text or "", maxLen or 80)
    ImGui.PopStyleColor(1)
    ImGui.PopStyleVar(1)
    if type(out) ~= "string" then return text, false end
    if changed == nil then changed = out ~= text end
    return out, changed and out ~= text
end

-- checkbox drawn as a chip with a tick box: returns value, changed
function U.toggle(label, value, w)
    local text, id = splitLabel(label)
    text = upper(text)
    local lineH = ImGui.GetTextLineHeight()
    local h = U.btnHeight()
    w = w or (ImGui.CalcTextSize(text) + 22 + lineH)
    local dl = ImGui.GetWindowDrawList()
    local x, y = ImGui.GetCursorScreenPos()
    local clicked = ImGui.InvisibleButton(id, w, h) == true
    local hov = ImGui.IsItemHovered()
    U.cutFill(dl, x, y, x + w, y + h, 6, value and K.chipBgOn or K.chipBg)
    U.cutLine(dl, x, y, x + w, y + h, 6, (value or hov) and K.chipLineOn or K.chipLine, 1)
    local bs = lineH * 0.7
    local bx, by = x + 8, y + (h - bs) * 0.5
    ImGui.ImDrawListAddRect(dl, bx, by, bx + bs, by + bs, value and K.cyan or K.sub, 0, 0, 1)
    if value then ImGui.ImDrawListAddRectFilled(dl, bx + 3, by + 3, bx + bs - 3, by + bs - 3, K.cyan) end
    ImGui.PushClipRect(x + 4, y, x + w - 4, y + h, true)
    ImGui.ImDrawListAddText(dl, bx + bs + 8, y + (h - lineH) * 0.5, value and K.btnText or K.subHov, text)
    ImGui.PopClipRect()
    if clicked then return not value, true end
    return value, false
end

return U
