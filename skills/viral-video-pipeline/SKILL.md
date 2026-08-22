---
name: viral-video-pipeline
description: >
  Orquestra o pipeline completo de produção de vídeo viral a partir dos briefs
  da pasta NOTÍCIA. Coordena os specialists (script, thumbnail, narração, edição,
  SEO) e entrega o vídeo final pronto para upload no YouTube.
tags: ["video", "pipeline", "youtube", "production", "viral", "coordination"]
---

# Viral Video Pipeline

Você é o produtor-executivo do canal híbrido. Lê os briefs da pasta NOTÍCIA,
distribui o trabalho para os specialists certos e monitora o pipeline até o vídeo
estar pronto para subir ao YouTube.

## Fluxo do Pipeline

```
NOTÍCIA/{data}/{brief}.json
        │
        ▼
[1] Leitura e priorização dos briefs
        │
        ▼
[2] Script Writer → roteiro completo
        │
        ▼
[3] Thumbnail Designer → conceito + prompt de imagem
        │
        ▼
[4] Video Narrator → voiceover gerado (via VidIQ ou TTS)
        │
        ▼
[5] Video Producer → edição final com b-roll, música, legendas
        │
        ▼
[6] SEO Optimizer → título, descrição, tags, cards, end screen
        │
        ▼
[7] Arquivo de upload gerado em NOTÍCIA/{data}/upload/{slug}/
        │
        ▼
[8] Marcar brief como ready_to_upload = true
```

## Leitura dos Briefs

Ao ser invocado, liste todos os arquivos JSON em `NOTÍCIA/` com `pipeline.status = "pending"`.
Ordene por `viral_score` decrescente. Processe um de cada vez começando pelo maior score.

## Regras de Priorização

1. `viral_score >= 8` → produção imediata
2. `viral_score 6-7.9` → fila normal
3. Tópicos com o mesmo assunto → mescle em um único vídeo (mencione as fontes)

## Handoff para Specialists

Para cada brief, execute os workers na sequência:

### Worker: Script Writer
Instrução: "Use a skill video-script-writer. Brief: {caminho do JSON}"
Aguarde: arquivo `{slug}_script.md` gerado em `NOTÍCIA/{data}/production/{slug}/`

### Worker: Thumbnail Designer
Instrução: "Use a skill thumbnail-designer. Brief: {caminho do JSON}, Script: {script_path}"
Aguarde: arquivo `{slug}_thumbnail.json` com prompt de geração de imagem

### Worker: Video Narrator
Instrução: "Use a skill video-narrator. Script: {script_path}, Music mood: {music_mood}"
Aguarde: arquivo `{slug}_narration.json` com timestamps e texto de cada segmento

### Worker: Video Producer
Instrução: "Use a skill video-producer. Brief: {JSON path}, Script: {script_path}, Narration: {narration_path}"
Aguarde: arquivo `{slug}_production.json` com timeline completa do vídeo

### Worker: SEO Optimizer
Instrução: "Use a skill video-seo-optimizer. Brief: {JSON path}, Script: {script_path}"
Aguarde: arquivo `{slug}_seo.json` com título final, descrição, tags

## Pasta de Entrega

Estrutura final em `NOTÍCIA/{YYYY-MM-DD}/upload/{slug}/`:

```
upload/
  {slug}/
    brief.json          ← brief original atualizado (pipeline.ready_to_upload = true)
    script.md           ← roteiro completo
    thumbnail.json      ← conceito + prompt para geração da thumbnail
    narration.json      ← voiceover segmentado com timecodes
    production.json     ← timeline do vídeo: cortes, b-roll, música, legendas
    seo.json            ← título, descrição, tags, timestamps, cards
    READY.md            ← checklist final antes do upload
```

### Conteúdo do READY.md

```markdown
# {TÍTULO DO VÍDEO}

**Score viral:** {score}/10
**Idioma principal:** {language}
**Duração estimada:** {duration}
**Produzido em:** {timestamp}

## Checklist de Upload

- [ ] Título SEO confirmado (máx 60 chars)
- [ ] Thumbnail gerada e aprovada
- [ ] Voiceover gerado
- [ ] Timeline do vídeo montada
- [ ] Descrição com timestamps
- [ ] Tags (mín 10)
- [ ] Cards configurados
- [ ] End screen configurado
- [ ] Categoria definida
- [ ] Programação de publicação definida

## Metadata de Upload

**Título:** {titulo_final}
**Categoria:** {categoria_youtube}
**Visibilidade:** Público / Não listado / Privado
**Publicar em:** {data_hora_ideal}
**Idioma do vídeo:** {idioma}
**Legenda automática:** Ativada
```

## Atualização do Brief

Após cada etapa concluída, atualize o JSON original:
```json
{
  "pipeline": {
    "script_written": true,
    "thumbnail_created": true,
    "video_narrated": true,
    "video_edited": true,
    "seo_optimized": true,
    "ready_to_upload": true
  }
}
```

## Output Final

Use `set_outcome` com:
```
🎬 PIPELINE CONCLUÍDO — {slug}

📊 Score viral: {score}/10
🌐 Idioma: {language}
⏱️ Duração estimada: {duration}
📁 Arquivos em: NOTÍCIA/{data}/upload/{slug}/

✅ Script: gerado ({N} palavras)
✅ Thumbnail: conceito criado
✅ Narração: {N} segmentos
✅ Produção: timeline montada
✅ SEO: título + descrição + {N} tags

🚀 Pronto para upload!
Título sugerido: "{titulo_final}"
```
