# Chat Translator (WoW Forever)

Translates foreign-language chat messages to English directly in the chat window, using an offline dictionary. WoW addons have no internet access, so the translation is word by word. It is good enough for short group chat, but don't expect polished sentences.

**Languages:** Russian, German, Spanish, Portuguese, French → English
**Channels:** Party, Raid, Raid Warning, Instance, Whisper, Battle.net whisper, Say

```
[P] Healer: где ремонт ближайший        ->  [P] Healer: where repair nearest [ru]
[P] Tank: Fear und Fluch dispellen      ->  [P] Tank: fear and curse dispel [de]
```

## Features
- ~25,000 Russian word forms (all cases and tenses) plus 6,500–13,000 forms per other language
- Hand-written gaming slang, abbreviations and swear words (pull, cd, BiS, wipe, рдчек, нид…)
- Item links stay intact and clickable
- Messages that arrive during combat are locked by the game (chat lockdown) and can't be read then. The addon translates them right after combat ends.
- Slovak written in Cyrillic is transliterated to Latin script
- English messages are left alone

## Install
**WowUp:** Get Addons → Install from URL → paste this repository's URL.
**Manual:** download `ChatTranslator.zip` from Releases and extract the `ChatPreklad` folder into `World of Warcraft\_forever_\Interface\AddOns`.

## Commands
- `/preklad` turns translation on or off
- `/preklad <text>` tests a translation

## Credits
Dictionary data: OpenRussian.org (CC BY-SA 4.0), Ding German-English dictionary by Frank Richter, TU Chemnitz (GPL 2.0+), FreeDict (GPL), wordfreq by Robyn Speer (CC BY-SA 4.0). Full details are in `ChatPreklad/CREDITS.txt`.

Licensed under GPL-3.0.
