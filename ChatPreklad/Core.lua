-- ChatPreklad: slovnikovy preklad chatu (ru/de/es/pt/fr -> en), bez internetu.
local ADDON, ns = ...
ns.dict = ns.dict or {}
ns.phrases = ns.phrases or {}
ns.gen = ns.gen or {} -- vygenerovane slovniky (Gen_xx.lua), pouziju sa az ked rucny nic nenajde

local LATIN = { "de", "es", "pt", "fr" }
-- znaky, ktore silno naznacuju jazyk (bonus pri rozpoznavani)
local HINTS = { de = { "ß", "ä", "ö", "ü" }, es = { "ñ", "¿", "¡" }, pt = { "ã", "õ" }, fr = { "è", "ê", "ù", "œ", "ç" } }
local WORD = "[%a\128-\255]+"

-- lowercase aj pre azbuku a akcentovane latinske znaky; ё -> е
local function u8(cp)
  if cp < 0x80 then return string.char(cp) end
  return string.char(0xC0 + math.floor(cp / 64), 0x80 + cp % 64)
end
local LOWER = {}
for cp = 0x410, 0x42F do LOWER[u8(cp)] = u8(cp + 0x20) end
for cp = 0xC0, 0xDE do if cp ~= 0xD7 then LOWER[u8(cp)] = u8(cp + 0x20) end end
LOWER[u8(0x401)] = u8(0x435); LOWER[u8(0x451)] = u8(0x435)
-- \204\128/\204\129 = kombinovany prizvuk (ба́бушка), odstranit
local function lower(s) return (s:lower():gsub("\204[\128\129]", ""):gsub("[\192-\223][\128-\191]", LOWER)) end
ns.lower = lower
local TRANSLIT = { ["а"] = "a", ["б"] = "b", ["в"] = "v", ["г"] = "g", ["д"] = "d", ["е"] = "e", ["ж"] = "ž", ["з"] = "z", ["и"] = "i", ["й"] = "j", ["к"] = "k", ["л"] = "l", ["м"] = "m", ["н"] = "n", ["о"] = "o", ["п"] = "p", ["р"] = "r", ["с"] = "s", ["т"] = "t", ["у"] = "u", ["ф"] = "f", ["х"] = "h", ["ц"] = "c", ["ч"] = "č", ["ш"] = "š", ["щ"] = "šč", ["ъ"] = "", ["ы"] = "y", ["ь"] = "", ["э"] = "e", ["ю"] = "ju", ["я"] = "ja", ["ё"] = "jo" }

-- presne slovo, inak kmen "slov*" (odrezanie max 4 znakov koncovky, kmen min 3 znaky)
local function lookup(d, w, g)
  local t = d[w] or d[w .. "*"]
  if t then return t end
  local starts = {}
  for p in w:gmatch("()[^\128-\191]") do starts[#starts + 1] = p end
  local n = #starts
  for k = n - 1, math.max(3, n - 4), -1 do
    t = d[w:sub(1, starts[k + 1] - 1) .. "*"]
    if t then return t end
  end
  return g and g[w]
end

local function detect(s)
  if s:find("\208[\144-\191]") or s:find("\209[\128-\143]") then return "ru" end
  local score, long, en = {}, {}, 0
  for _, l in ipairs(LATIN) do
    score[l], long[l] = 0, 0
    for _, h in ipairs(HINTS[l]) do if s:find(h, 1, true) then score[l] = score[l] + 2 end end
  end
  for w in s:gmatch(WORD) do
    if ns.dict.en[w] then en = en + 1 end
    local chars = #w:gsub("[\128-\191]", "")
    for _, l in ipairs(LATIN) do
      if lookup(ns.dict[l], w, ns.gen[l]) then
        score[l] = score[l] + 1
        if chars >= 4 then long[l] = long[l] + 1 end
      end
    end
  end
  local best, bs = nil, 0
  for _, l in ipairs(LATIN) do if score[l] > bs then best, bs = l, score[l] end end
  -- jedine kratke slovo (war?, si, oui) je len hadanie -> nechat original
  if bs == 1 and long[best] == 0 then return nil end
  if best and bs > en then return best end
end

local function isLetter(c) return c ~= "" and c:find("^[%a\128-\255]") ~= nil end

-- vrati prelozeny text a jazyk, alebo nil (nechat original)
function ns.Translate(msg)
  local saved = {}
  local function keep(x) saved[#saved + 1] = x; return "\1" .. #saved .. "\1" end
  local s = msg:gsub("|c%x%x%x%x%x%x%x%x|H.-|h.-|h|r", keep):gsub("|H.-|h.-|h", keep):gsub("|T.-|t", keep)
  s = lower(s):gsub("\226\128\153", "'") -- ’ -> '
  local lang = detect(s)
  if not lang then return nil end
  s = s:gsub("\194[\161\171\187\191]", "") -- ¡ « » ¿ by sa inak prilepili k slovu
  local d, changed = ns.dict[lang], false

  -- slovencina pisana azbukou: ak rustina pozna menej ako polovicu slov, prepis do latinky
  if lang == "ru" then
    local n, known = 0, 0
    for w in s:gmatch(WORD) do
      n = n + 1
      if lookup(d, w, ns.gen.ru) then known = known + 1 end
    end
    if n >= 2 and known * 2 < n then
      s = s:gsub("[\208\209][\128-\191]", TRANSLIT)
      s = s:gsub("\1(%d+)\1", function(i) return saved[tonumber(i)] end)
      return s, "sk"
    end
  end

  for p, r in pairs(ns.phrases[lang] or {}) do
    local i = 1
    while true do
      local a, b = s:find(p, i, true)
      if not a then break end
      if not isLetter(s:sub(a - 1, a - 1)) and not isLetter(s:sub(b + 1, b + 1)) then
        local ph = keep(r)
        s = s:sub(1, a - 1) .. ph .. s:sub(b + 1)
        i = a + #ph; changed = true
      else
        i = b + 1
      end
    end
  end

  if lang == "fr" then s = s:gsub("'", " ") end -- j'ai -> j ai
  s = s:gsub(WORD, function(w)
    local t = lookup(d, w, ns.gen[lang])
    if t then changed = true; return t end
    if lang == "ru" and w:find("[\208\209]") then -- nezname ruske slovo / meno -> latinka
      changed = true
      return (w:gsub("[\208\209][\128-\191]", TRANSLIT))
    end
  end)
  if not changed then return nil end
  s = s:gsub("\1(%d+)\1", function(i) return saved[tonumber(i)] end)
  s = s:gsub("  +", " "):gsub("^ ", ""):gsub(" ([,%.%?!])", "%1")
  return s, lang
end

-- ===== WoW cast (v testoch neexistuje CreateFrame) =====
if not CreateFrame then return end

local EVENTS = {
  "CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER", "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER",
  "CHAT_MSG_RAID_WARNING", "CHAT_MSG_INSTANCE_CHAT", "CHAT_MSG_INSTANCE_CHAT_LEADER", "CHAT_MSG_WHISPER",
  "CHAT_MSG_BN_WHISPER", "CHAT_MSG_SAY",
}

-- Pocas boja (chat lockdown) su spravy "secret values" a addon ich nesmie citat.
-- Odlozime ich a skusime prelozit po boji.
local isSecret = issecretvalue or function() return false end
local SHORT = { CHAT_MSG_PARTY = "P", CHAT_MSG_PARTY_LEADER = "P", CHAT_MSG_RAID = "R", CHAT_MSG_RAID_LEADER = "R",
  CHAT_MSG_RAID_WARNING = "RW", CHAT_MSG_INSTANCE_CHAT = "I", CHAT_MSG_INSTANCE_CHAT_LEADER = "I", CHAT_MSG_WHISPER = "W", CHAT_MSG_BN_WHISPER = "BN", CHAT_MSG_SAY = "S" }
local queue, seen = {}, {}

local function locked()
  if InCombatLockdown and InCombatLockdown() then return true end
  local f = C_ChatInfo and C_ChatInfo.InChatMessagingLockdown
  return f and f() or false
end

local function flush()
  if #queue == 0 or locked() then return end
  for _, q in ipairs(queue) do
    if not isSecret(q.msg) then
      local ok, out, lang = pcall(ns.Translate, q.msg)
      if ok and out then
        local who = (q.who and not isSecret(q.who)) and (q.who:gsub("%-.*", "") .. ": ") or ""
        DEFAULT_CHAT_FRAME:AddMessage("[" .. q.tag .. "] " .. who .. out .. " |cff888888[" .. lang .. "]|r")
      end
    end
  end
  queue = {}
end

local function filter(_, event, msg, who, ...)
  if ChatPrekladDB and ChatPrekladDB.off then return false end
  if isSecret(msg) then
    -- filter bezi pre kazde chat okno, odloz spravu len raz
    local id = select(9, ...) -- lineID; ak je tiez zapecatene, pouzi cas
    if id == nil or isSecret(id) then id = GetTime() end
    if not seen[id] and #queue < 30 then seen[id] = true; queue[#queue + 1] = { msg = msg, who = who, tag = SHORT[event] or "?" } end
    return false
  end
  local ok, out, lang = pcall(ns.Translate, msg)
  if ok and out then return false, out .. " |cff888888[" .. lang .. "]|r", who, ... end
  return false
end

local add = ChatFrame_AddMessageEventFilter or (ChatFrameUtil and ChatFrameUtil.AddMessageEventFilter)
for _, e in ipairs(EVENTS) do add(e, filter) end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
pcall(ev.RegisterEvent, ev, "ENCOUNTER_END")
ev:SetScript("OnEvent", function() C_Timer.After(1, flush) end)
C_Timer.NewTicker(3, function() pcall(flush); seen = {} end)

SLASH_CHATPREKLAD1 = "/preklad"
SlashCmdList.CHATPREKLAD = function(arg)
  ChatPrekladDB = ChatPrekladDB or {}
  if arg and arg ~= "" then
    local out, lang = ns.Translate(arg)
    print("|cff33ff99Preklad:|r " .. (out and (out .. " [" .. lang .. "]") or "(nič nerozpoznané)"))
    return
  end
  ChatPrekladDB.off = not ChatPrekladDB.off
  print("|cff33ff99Chat Translator:|r " .. (ChatPrekladDB.off and "vypnutý" or "zapnutý"))
end
