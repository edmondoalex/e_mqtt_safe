-- e_mqtt_contact - stub stile felma_nod
-- Per ora: nessun MQTT. Serve solo a verificare:
-- 1) Properties visibili
-- 2) Driver aggiungibile in Room
-- 3) Variabile aggiornata

local function trim(s)
  if not s then return "" end
  return (tostring(s):gsub("^%s+",""):gsub("%s+$",""))
end

local function lower(s) return string.lower(trim(s)) end

local function setFromCSV(csv)
  local m = {}
  csv = csv or ""
  for v in string.gmatch(csv, "([^,]+)") do
    m[lower(v)] = true
  end
  return m
end

local TRUESET = {}
local FALSESET = {}

function OnDriverInit()
  -- IMPORTANT: creare variabile test
  C4:AddVariable("CONTACT_STATE", "0", "BOOL")
end

function OnDriverLateInit()
  -- Carico sets
  TRUESET = setFromCSV(Properties["True Values"])
  FALSESET = setFromCSV(Properties["False Values"])
end

function OnPropertyChanged(name)
  if name == "True Values" or name == "False Values" then
    TRUESET = setFromCSV(Properties["True Values"])
    FALSESET = setFromCSV(Properties["False Values"])
  end
end

-- Funzione di test: simula un payload scritto nella property "Last Payload"
-- Tu puoi cambiare "Last Payload" da composer? (è readonly quindi no)
-- quindi lo aggiorniamo noi quando arriva un valore.
local function ApplyPayload(payload)
  payload = trim(payload)
  Properties["Last Payload"] = payload  -- alcuni sistemi lo permettono, altri no; in caso ignorare
  local p = lower(payload)

  if TRUESET[p] then
    C4:SetVariable("CONTACT_STATE", "1")
  elseif FALSESET[p] then
    C4:SetVariable("CONTACT_STATE", "0")
  end
end

-- SOLO per test: dopo 5 sec metti 1
C4:AddTimer(1, 5, "SECONDS", false)
function OnTimerExpired(id)
  if id == 1 then
    ApplyPayload("OPEN")
  end
end
