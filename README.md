# LAB1095 Agents guide

Step-by-step guide (PT-BR) for connecting Gmail, Calendar, Drive, Slack and WhatsApp to your LAB1095 Agents bot.

Live at https://agents.lab1095.dev/guide/ — the `lab1095-guide` Cloudflare Worker serves these files from `main`.

This repo holds only the built output. The source lives in the Rakazo workspace (`guia/`): edit `guia/src/template.html`, run `python3 guia/src/build.py`, then copy `index.html` and `media/` here. Videos are rendered with `guia/clips/render.mjs`.

Bot shapes come from [Rakazo](https://github.com/rakazo-ai/rakazo) (Apache 2.0).
