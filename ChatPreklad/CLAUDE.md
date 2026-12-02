# Chat Translator (priečinok ChatPreklad) – WoW Forever addon

Prekladá cudzojazyčné správy v chate (ru/de/es/pt/fr → angličtina) priamo v hre pomocou slovníka, slovo po slove.
Addony vo WoW nemajú internet ani prístup k súborom, takže žiadne API prekladače tu nefungujú, všetko je v slovníkoch.

## Súbory
- `Core.lua`: rozpozná jazyk, preloží správu (`ns.Translate(msg)` vráti `text, jazyk` alebo `nil`), chat filter, `/preklad`.
- `Dict_xx.lua`: slovníky. `ns.dict.xx` = slová, `ns.phrases.xx` = viacslovné frázy (prekladajú sa ako prvé).
- `Gen_xx.lua`: VYGENEROVANÉ slovníky (`ns.gen.xx`), tisíce najčastejších slov vo všetkých tvaroch: wordfreq + OpenRussian (ru), Ding (de), FreeDict (es/pt/fr). Needituj ich ručne. Opravy a nové slová patria do `Dict_xx.lua`, ktorý má vždy prednosť (najprv presné slovo, potom kmeň `*`, až potom Gen).
- `Gen_en.lua`: 4000 najčastejších anglických slov na rozpoznanie angličtiny.
- `Dict_en.lua`: anglické slová. Ak ich je v správe viac ako cudzích, správa sa neprekladá.
- `test.lua`: testy mimo hry, spúšťa sa cez `lua5.1 test.lua` (alebo `lua test.lua`).

## Pravidlá pre slovníky
- Kľúče malými písmenami; v ruštine bez `ё` (píš `е`).
- `"slov*"` = kmeň: pokryje koncovky do 4 znakov (kmeň aspoň 3 znaky). Hodí sa hlavne pre ruské pády.
- Prázdny preklad `""` slovo vypustí (napr. ruské `же`, francúzske `ne`).
- Kód musí byť Lua 5.1 (WoW): žiadne `goto`, `//`, `utf8.*`.
- Interface verzia WoW Forever: `16001` (v `ChatPreklad.toc`).

## Prekladané kanály
Party, Party Leader, Raid, Raid Leader, Raid Warning, Instance, Instance Leader, Whisper, Battle.net whisper, Say (`EVENTS` v `Core.lua`).

## Po zmene
1. Ak je Lua dostupná, spusti testy a pridaj do `test.lua` príklad pre novú vec.
2. V hre `/reload`.

## Keď pošlem zle preloženú správu z chatu
1. Zisti jazyk a slová, ktoré chýbajú alebo sú zle preložené (často z `Gen_xx.lua`), a v `Dict_xx.lua`, doplň s anglickým prekladom (ruské slová s koncovkami ako kmeň `*`, ustálené spojenia do `ns.phrases.xx`).
2. Pridaj správu do `cases` v `test.lua`, spusti testy (ak je Lua dostupná) a ukáž preklad pred a po.
3. Pripomeň mi dať v hre `/reload`.
