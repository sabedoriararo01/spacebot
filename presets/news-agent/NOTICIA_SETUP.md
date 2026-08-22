# Setup da Pasta NOTÍCIA

Este documento descreve como configurar e usar a pasta `NOTÍCIA` — o hub central
do canal viral entre o News Agent e o pipeline de produção de vídeo.

## Criação Inicial

Na primeira execução, o News Agent cria automaticamente a estrutura de pastas.
Para criar manualmente:

```bash
mkdir -p NOTÍCIA/$(date +%Y-%m-%d)/production
mkdir -p NOTÍCIA/upload
```

## Estrutura Completa

```
NOTÍCIA/
├── README.md                          ← este arquivo
├── {YYYY-MM-DD}/                      ← pasta por data
│   ├── {HH-MM}_{slug}.json           ← brief do news scout
│   ├── {HH-MM}_{slug-2}.json
│   └── production/
│       └── {slug}/
│           ├── script.md             ← script writer
│           ├── thumbnail.json        ← thumbnail designer
│           ├── narration.json        ← video narrator
│           ├── production.json       ← video producer
│           └── seo.json              ← seo optimizer
└── upload/
    └── {slug}/
        ├── brief.json                ← brief final atualizado
        ├── script.md
        ├── thumbnail.json
        ├── narration.json
        ├── production.json
        ├── seo.json
        └── READY.md                  ← checklist de upload
```

## Status do Pipeline

Cada brief JSON tem um campo `pipeline` com o status de cada etapa:

| Campo | Significado |
|---|---|
| `status: "pending"` | Aguardando início da produção |
| `script_written: true` | Roteiro concluído |
| `thumbnail_created: true` | Thumbnail desenhado |
| `video_narrated: true` | Narração preparada |
| `video_edited: true` | Timeline de produção montada |
| `seo_optimized: true` | SEO otimizado |
| `ready_to_upload: true` | Vídeo completo, pronto para upload |
| `uploaded: true` | Publicado no YouTube |

## Ciclo de Vida de um Brief

```
[CRIADO pelo scout]
     │
     ▼
status: "pending"
     │
     ▼
[PRODUÇÃO INICIADA]
     │
     ▼
script_written → thumbnail_created → video_narrated
     │
     ▼
video_edited → seo_optimized
     │
     ▼
ready_to_upload: true
     │
     ▼
[UPLOAD MANUAL ou AUTOMÁTICO]
     │
     ▼
uploaded: true | youtube_url: "https://youtu.be/..."
```

## VidIQ Integration

O News Agent está integrado com o VidIQ via MCP para:
- Buscar vídeos em tendência (`vidiq_trending_videos`)
- Pesquisa de keywords (`vidiq_keyword_research`)
- Análise de outliers (`vidiq_outliers`)
- Geração de títulos (`vidiq_generate_titles`)
- Geração de scripts (`vidiq_generate_script`)
- Geração de thumbnails (`vidiq_generate_thumbnail`)
- Geração de voiceover (`vidiq_voiceover_generate`)

Certifique-se que o VidIQ MCP está autenticado antes da primeira execução.
