# Claude-skills-plugin

Kumpulan Agent Skills untuk Claude Code, dikurasi dan dipasang dari beberapa repo open-source.
Setiap skill ditulis oleh pembuat aslinya (lihat tabel di bawah) dan hanya disalin ke sini
untuk kebutuhan instalasi pribadi/backup. Hak cipta dan lisensi tetap milik repo asal masing-masing.

## Isi

245 skill dari 18 paket:

| Paket | Sumber | Lisensi | Jumlah skill |
|---|---|---|---|
| Three.js Skills | [threejs-skills](https://github.com/cloudai-x/threejs-skills.git) | MIT | 13 |
| GSAP AI Skills | [gsap-skills](https://github.com/greensock/gsap-skills.git) | MIT | 8 |
| Design DNA | [design-dna](https://github.com/zanwei/design-dna.git) | MIT | 1 |
| Motion Design Skill | [motion-design-skill](https://github.com/lottiefiles/motion-design-skill.git) | MIT | 1 |
| Genjutsu | [genjutsu](https://github.com/AThevon/genjutsu.git) | MIT | 4 |
| Founder Skill | [founder-skill](https://github.com/Jakeschincariol/founder-skill.git) | MIT | 11 |
| Playwright Skill | [playwright-skill](https://github.com/lackeyjb/playwright-skill.git) | MIT | 1 |
| Headroom (skill only) | [headroom](https://github.com/headroomlabs-ai/headroom.git) | Apache-2.0 | 1 |
| Humanizer | [humanizer](https://github.com/blader/humanizer.git) | MIT | 1 |
| Marketing Skills | [marketingskills](https://github.com/coreyhaines31/marketingskills.git) | MIT | 53 |
| Skills For Real Engineers | [mattpocock-skills](https://github.com/mattpocock/skills.git) | MIT | 27 |
| Caveman (skill only) | [caveman](https://github.com/JuliusBrussee/caveman.git) | Apache-2.0 / MIT | 1 |
| Superpowers | [superpowers](https://github.com/obra/superpowers.git) | MIT | 15 |
| Claude BugHunter | [Claude-BugHunter](https://github.com/elementalsouls/Claude-BugHunter.git) | MIT / CC BY 4.0 | 88 |
| Graphify (skill only) | [graphify](https://github.com/Graphify-Labs/graphify.git) | Apache-2.0 / MIT | 1 |
| Rust Anything (skill only) | [rust-anything](https://github.com/erkamyaman/rust-anything.git) | MIT | 1 |
| PCB Skill (skill only) | [pcb-skill](https://github.com/daishuge/pcb-skill.git) | MIT | 1 |
| Anthropic Official (skills) | [claude-plugins-official](https://github.com/anthropics/claude-plugins-official.git) | Apache-2.0 | 17 |

## Cara pakai

Salin folder skill yang dibutuhkan ke `~/.claude/skills/` (berlaku di semua project) atau
`.claude/skills/` di root sebuah project (khusus project itu), lalu restart/mulai sesi Claude Code baru.

```bash
git clone https://github.com/yogaariyanto312/Claude-skills-plugin.git
cp -r Claude-skills-plugin/<nama-skill> ~/.claude/skills/
```

## Auto-update

`_update-skills.ps1` membaca `_skills-manifest.json`, menarik ulang tiap repo sumber, dan menimpa
skill yang berubah saja. Di mesin asal, script ini dijadwalkan mingguan lewat Windows Task Scheduler
(`ClaudeCodeSkillsAutoUpdate`).

## Catatan instalasi & keamanan

- Beberapa repo sumber (headroom, caveman, superpowers) menyediakan plugin penuh dengan hook,
  proxy, atau MCP server yang otomatis jalan saat dipasang sebagai plugin. Di sini **hanya file
  skill (SKILL.md dkk.) yang diambil** — bagian aktif/otomatis itu sengaja tidak disertakan.
- `Claude BugHunter` berisi metodologi keamanan ofensif (bug bounty / red team). Gunakan hanya
  pada target yang Anda miliki atau yang mengizinkan pengujian.
- Lisensi: setiap paket membawa lisensinya sendiri dari repo asal (lihat tabel di atas dan link
  repo masing-masing untuk teks lisensi lengkap).
