-- WoWFA WotLK lane (docs/WOTLK_PORT.md section 2): 3.3.5a shims.
-- The ONLY global is the table WoWFA_Compat. Nothing here defines C_Timer, SetShown or any
-- other modern name globally: other 3.3.5 addons sniff those globals to detect the client.
-- W1: the table exists and is tested; Core.lua starts reading it in W3.

local C = {}
WoWFA_Compat = C
C.flavour = "wotlk"

function C.SetShown(f, show)
    if show then
        f:Show()
    else
        f:Hide()
    end
end

function C.SetColorTexture(t, r, g, b, a)
    if t.SetColorTexture then
        return t:SetColorTexture(r, g, b, a)
    end
    return t:SetTexture(r, g, b, a)
end

-- 3.3.5 return order: title, level, questTag, suggestedGroup, isHeader, isCollapsed,
-- isComplete, isDaily, questID. The Classic order differs (gap 2 in the plan), so callers
-- read named fields only. The quest id falls back to the quest link (Hquest:<id>:<level>).
function C.QLogTitle(i)
    local title, level, tag, group, isHeader, collapsed, complete, daily, qid = GetQuestLogTitle(i)
    if not title then
        return nil
    end
    local r = {
        title = title, level = level, tag = tag, group = group,
        isHeader = isHeader and true or false, collapsed = collapsed and true or false,
        complete = complete, daily = daily and true or false, id = qid,
    }
    if (type(r.id) ~= "number" or r.id <= 0) and not r.isHeader and type(GetQuestLink) == "function" then
        local link = GetQuestLink(i)
        r.id = type(link) == "string" and tonumber(string.match(link, "Hquest:(%d+)")) or nil
    end
    return r
end

-- one shared OnUpdate frame for delayed calls (3.3.5 has no C_Timer)
local queue, driver = {}, nil
function C.After(sec, fn)
    if not driver then
        driver = CreateFrame("Frame")
        driver:Hide()
        driver:SetScript("OnUpdate", function(self, elapsed)
            local now = GetTime()
            local keep = {}
            for _, job in ipairs(queue) do
                if now >= job.t then
                    local ok, err = pcall(job.fn)
                    if not ok and geterrorhandler then
                        geterrorhandler()(err)
                    end
                else
                    keep[#keep + 1] = job
                end
            end
            queue = keep
            if #queue == 0 then
                self:Hide()
            end
        end)
    end
    queue[#queue + 1] = { t = GetTime() + (tonumber(sec) or 0), fn = fn }
    driver:Show()
end
