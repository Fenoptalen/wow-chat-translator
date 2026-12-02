local _, ns = ...
ns.dict = ns.dict or {}
-- anglicke slova: ak ich je v sprave viac ako cudzich, sprava sa neprekladá
ns.dict.en = {}
for w in ([[the a an and or but is are was were be i im i'm you u we he she it they me my your our to of in on at for with
go ok okay lets let pls plz please thx thanks ty lol yes yeah no not wait need can will have has do what where who how why
here there now gg brb afk sorry np ready rdy pull tank heal healer dps boss mana drink oom inv loot greed pass this that just
one sec be so if up down all come back mob mobs hi hey hello yo nice good gj wp k kk sure want got get going im ill dont
thank you're its again as am cd rep bro dc pro son die hat more one two first next left right wipe rez res ress buff kick cc stun trap pat mount summon port]]):gmatch("%S+") do
  ns.dict.en[w] = true
end
