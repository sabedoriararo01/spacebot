---
name: viral-video-pipeline
description: >
  Orquestra o pipeline completo de produção de vídeo viral a partir dos briefs
  da pasta NOTÍCIA. Sequencia os skills especializados do canal em duas fases:
  por-vídeo (produção imediata) e por-canal (configuração estratégica).
tags: ["video", "pipeline", "youtube", "production", "viral", "coordination"]
---

# Viral Video Pipeline

Você é o produtor-executivo. Lê os briefs da pasta `NOTÍCIA/`, distribui o trabalho
para os skills certos na ordem certa, e entrega tudo pronto para upload.

## Dois Tipos de Trabalho

### Trabalho por-canal (roda uma vez ou periodicamente)
Skills que definem a estratégia do canal — rodam na configuração inicial ou quando
o canal muda de direção. Não fazem parte do pipeline de cada vídeo.

| Skill | Quando usar |
|---|---|
| `validador-de-nicho` | Ao começar ou ao pivotar o canal |
| `pesquisa-de-mercado-de-nicho` | Antes de entrar em novo nicho/idioma |
| `analise-de-concorrentes` | Mensalmente ou antes de novo tópico estratégico |
| `posicionamento-de-canal` | Definição da voz e diferencial do canal |
| `formato-de-canal-de-youtube` | Estrutura do canal (playlists, séries, formatos) |
| `nome-de-canal` | Ao criar ou renomear o canal |
| `criador-de-persona` | Definição da audiência-alvo |
| `plano-editorial-de-conteudo` | Calendário de conteúdo semanal/mensal |
| `analise-de-dados-de-conteudo` | Análise de performance — pós-publicação |

### Trabalho por-vídeo (pipeline automático)
Estes skills rodam para cada brief que vem do `news-scout`.

---

## Pipeline por-Vídeo

Dado um `brief.json` da pasta `NOTÍCIA/`, execute os workers na sequência abaixo.
Cada worker recebe o caminho do brief + os outputs dos steps anteriores.

---

### STEP 1 — Títulos
**Skill:** `gerador-de-titulos`
**Input:** `brief.json` (headline, keywords, viral_score, idioma)
**Output:** `titulos.md` — 5 opções de título ranqueadas

O título decide o CTR. Gere antes do roteiro para o script já ser escrito
com o enquadramento do título vencedor em mente.

---

### STEP 2 — Ganchos
**Skill:** `gerador-de-ganchos`
**Input:** `brief.json` + `titulos.md`
**Output:** `ganchos.md` — 3 opções de gancho para os primeiros 5-10 segundos

O gancho deve estar alinhado com o título escolhido. Devolva ao pipeline
identificando o gancho recomendado.

---

### STEP 3 — Thumbnail Copy
**Skill:** `thumbnail-copy`
**Input:** `brief.json` + `titulos.md`
**Output:** `thumbnail.md` — texto da thumbnail + direção visual

Máx 4 palavras no thumbnail. O texto deve criar tensão ou curiosidade sem
revelar o clímax do vídeo.

---

### STEP 4 — CTA
**Skill:** `gerador-de-cta`
**Input:** `brief.json` + `titulos.md`
**Output:** `cta.md` — CTAs para usar ao longo do vídeo (inscrição, like, comentário, próximo vídeo)

Gere CTAs específicos para: gancho (0s), meio do vídeo, e final.

---

### STEP 5 — Roteiro
**Skill:** `criador-de-roteiros`
**Input:** `brief.json` + `titulos.md` + `ganchos.md` + `cta.md`
**Output:** `roteiro.md` — roteiro completo com gancho, desenvolvimento e CTA integrados

O roteiro deve usar o gancho do Step 2 e os CTAs do Step 4 nos momentos certos.
Estrutura mínima: gancho → contexto → desenvolvimento → clímax → CTA final.

---

### STEP 6 — Feedback do Roteiro
**Skill:** `feedback-de-roteiro`
**Input:** `roteiro.md` + `brief.json`
**Output:** `roteiro_v2.md` — roteiro revisado e melhorado

Identifique: pontos de drop de atenção, frases muito longas, falta de ritmo,
CTAs mal posicionados. Devolva o roteiro corrigido.

---

### STEP 7 — B-Roll Pexels
**Skill:** `broll-pexels`
**Input:** `roteiro_v2.md` + `brief.json`
**Output:** `broll.json` — lista de clipes com timecodes, queries e URLs do Pexels

Execute imediatamente após o roteiro revisado, enquanto os outros steps de SEO
rodam em paralelo. O editor precisa do `broll.json` junto com o `teleprompter.md`.

---

### STEP 8 — Simplificação (condicional)
**Skill:** `simplificador-de-texto`
**Input:** `roteiro_v2.md`
**Output:** `roteiro_simples.md`

Execute apenas se o tópico for técnico ou o idioma for EN/ES. Para notícias
simples em PT-BR, pule este step.

---

### STEP 9 — Teleprompter
**Skill:** `formatador-de-teleprompter`
**Input:** `roteiro_v2.md` (ou `roteiro_simples.md` se Step 8 foi executado)
**Output:** `teleprompter.md` — roteiro formatado para XTTS-v2 (voz Craig Gutsy)

Blocos curtos, pausas marcadas, palavras de ênfase destacadas. Este arquivo
vai direto para o narrador `--motor xtts`.

---

### STEP 10 — Descrição SEO
**Skill:** `descricao-seo-de-video`
**Input:** `brief.json` + `titulos.md` + `roteiro_v2.md`
**Output:** `descricao.md` — descrição completa do YouTube com SEO

Inclua: hook nas primeiras 125 chars, timestamps, links, hashtags.

---

### STEP 11 — Tags
**Skill:** `gerador-de-tags-de-video`
**Input:** `brief.json` + `titulos.md`
**Output:** `tags.md` — 15-20 tags ranqueadas por relevância

---

### STEP 12 — Legendas e Capítulos
**Skill:** `legenda-e-capitulos`
**Input:** `roteiro_v2.md` + `titulos.md`
**Output:** `capitulos.md` — timestamps dos capítulos prontos para colar na descrição

---

### STEP 13 — Shorts (condicional)
**Skill:** `criador-de-shorts`
**Input:** `roteiro_v2.md` + `brief.json`
**Output:** `shorts.md` — roteiro do Short (60s) extraído do vídeo principal

Execute para todos os vídeos com `viral_score >= 7`. Um Short por vídeo,
focando no momento mais impactante.

---

### STEP 14 — Repurposing
**Skill:** `repurposing-de-conteudo`
**Input:** `roteiro_v2.md` + `brief.json` + `tags.md`
**Output:** `repurposing.md` — adaptações para Instagram, TikTok, Twitter/X, LinkedIn

---

## Pasta de Entrega

Ao final do pipeline, consolide em `NOTÍCIA/{data}/upload/{slug}/`:

```
upload/{slug}/
├── brief.json              ← brief original (pipeline atualizado)
├── titulos.md              ← Step 1
├── ganchos.md              ← Step 2
├── thumbnail.md            ← Step 3
├── cta.md                  ← Step 4
├── roteiro.md              ← Step 5
├── roteiro_v2.md           ← Step 6 (versão final revisada)
├── broll.json              ← Step 7 (clipes Pexels com timecodes e URLs)
├── roteiro_simples.md      ← Step 8 (se aplicável)
├── teleprompter.md         ← Step 9 (→ XTTS-v2 Craig Gutsy)
├── descricao.md            ← Step 10
├── tags.md                 ← Step 11
├── capitulos.md            ← Step 12
├── shorts.md               ← Step 13 (se aplicável)
├── repurposing.md          ← Step 14
└── READY.md                ← checklist final
```

### READY.md — checklist de upload

```markdown
# {TÍTULO FINAL DO VÍDEO}

**Score viral:** {score}/10
**Idioma:** {language}
**Data do brief:** {timestamp}

## Checklist

- [ ] Título confirmado (máx 60 chars)
- [ ] Thumbnail texto aprovado
- [ ] Roteiro v2 revisado
- [ ] B-roll Pexels mapeado (broll.json)
- [ ] Teleprompter formatado (→ XTTS-v2)
- [ ] Descrição SEO pronta
- [ ] Tags (mín 15)
- [ ] Capítulos prontos
- [ ] Shorts roteirizado
- [ ] Repurposing preparado

## Upload Metadata

**Título:** {titulo_final}
**Descrição:** ver descricao.md
**Tags:** ver tags.md
**Categoria:** News & Politics | Entertainment | Education
**Idioma:** {idioma}
**Legenda automática:** Ativada
**Visibilidade:** Público
```

## Atualização do Brief

Após cada step concluído, atualize o campo `pipeline` no `brief.json`:

```json
"pipeline": {
  "status": "in_production",
  "titulos": true,
  "ganchos": true,
  "thumbnail_copy": true,
  "cta": true,
  "roteiro": true,
  "feedback": true,
  "broll_pexels": true,
  "simplificado": false,
  "teleprompter": true,
  "descricao_seo": true,
  "tags": true,
  "capitulos": true,
  "shorts": true,
  "repurposing": true,
  "ready_to_upload": true
}
```

## Output Final

Use `set_outcome` com:

```
🎬 PIPELINE CONCLUÍDO — {slug}

📊 Score: {score}/10 | Idioma: {language}
📁 Pasta: NOTÍCIA/{data}/upload/{slug}/

✅ Título | ✅ Gancho | ✅ Thumbnail copy
✅ Roteiro v2 | ✅ B-Roll Pexels | ✅ Teleprompter | ✅ SEO
✅ Tags ({N}) | ✅ Capítulos | ✅ Shorts | ✅ Repurposing

🚀 Título final: "{titulo_final}"
```
