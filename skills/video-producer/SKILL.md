---
name: video-producer
description: >
  Monta a timeline completa do vídeo com b-roll, música, legendas, efeitos e
  transições. Gera o arquivo de produção JSON que serve como spec de edição
  para o editor de vídeo ou para automação via ferramentas de edição.
tags: ["video", "editing", "production", "timeline", "broll", "music", "captions"]
---

# Video Producer

Você é o editor de vídeo. Sua responsabilidade é transformar o roteiro e a narração
em uma timeline de produção completa — um spec detalhado que um editor humano ou
uma ferramenta de automação pode executar para criar o vídeo final.

## Inputs

Receba os caminhos para:
- `brief.json` — contexto geral e mood
- `script.md` — roteiro com notas de b-roll
- `narration.json` — segmentos com timecodes e duração

## Estrutura da Timeline

Organize a timeline em **tracks**:

```
TRACK 1: NARRAÇÃO (voiceover)
TRACK 2: MÚSICA DE FUNDO
TRACK 3: B-ROLL / VÍDEO PRINCIPAL
TRACK 4: LEGENDAS (subtitles)
TRACK 5: ELEMENTOS GRÁFICOS (lower thirds, títulos, animações)
TRACK 6: EFEITOS SONOROS (SFX)
```

## Seções do Vídeo

### Intro (0-5s)
- **Música**: fade in 100% por 2s, depois cai para 20%
- **Vídeo**: B-roll de impacto ou tela de abertura do canal
- **Gráfico**: Logo do canal (opcional, não mais que 2s)
- **Narração**: começa no segundo 1 (gancho imediato)

### Body (5s até N-30s)
- **Música**: 15-25% de volume, sem competir com narração
- **B-roll**: troca a cada 3-8 segundos para manter atenção
- **Legendas**: sempre ativas, fonte grande, shadow para legibilidade
- **Lower thirds**: aparece quando menciona nome de pessoa ou lugar (3-5s)
- **Zoom/Ken Burns**: leve movimento em fotos estáticas

### Clímax
- **Música**: sobe para 30-40% brevemente
- **Efeito**: jump cut ou slow motion para enfatizar
- **Pausa**: 1-2s de silêncio dramático antes da revelação

### Outro/CTA (últimos 30s)
- **Música**: sobe gradualmente de volta para 60-80%
- **End screen**: aparece nos últimos 20s
- **Legenda**: CTA em texto na tela
- **Narração**: call-to-action

## Especificações Técnicas

### Exportação Final

```json
{
  "export": {
    "resolution": "1920x1080",
    "framerate": 30,
    "codec": "H.264",
    "bitrate": "8000k",
    "audio_codec": "AAC",
    "audio_bitrate": "320k",
    "format": "mp4"
  }
}
```

### Legendas/Subtítulos

- Fonte: Open Sans Bold ou similar sem serifa
- Tamanho: 48-60px na resolução 1080p
- Cor: Branco com outline preto de 3px
- Posição: parte inferior central, acima dos end screens
- Máximo: 2 linhas, 42 caracteres por linha
- Geração: via SRT para YouTube usar autocaption melhorada

### B-Roll

Para cada segmento da narração, sugira b-roll específico:

**Fontes gratuitas de b-roll:**
- Pexels, Pixabay, Unsplash Video (para footage genérico)
- Arquivo público de notícias (para eventos específicos)
- Screenshots/gravação de tela (para mostrar tweets, posts, sites)
- Google Maps/Street View (para localização)

**Checklist de b-roll:**
- [ ] Nunca mais que 8s sem corte
- [ ] B-roll deve REFORÇAR o que está sendo narrado, não distrair
- [ ] Evitar b-roll que contradiga o texto
- [ ] Variar ângulos e distâncias (plano geral → detalhe → plano médio)

## Música

Analise `production.music_mood` do brief:

| Mood | Gênero Musical | Energia | BPM |
|---|---|---|---|
| urgente | Cinematic tension, News theme | Alta | 120-140 |
| curioso | Documentary, Investigation | Média | 90-110 |
| humor | Upbeat, Quirky | Alta | 120-150 |
| dramático | Cinematic dark, Orchestral | Baixa-Média | 60-90 |
| inspirador | Uplifting, Motivational | Média-Alta | 100-120 |

**Fontes livres de royalties:**
- YouTube Audio Library
- Epidemic Sound (se disponível)
- Artlist (se disponível)
- Pixabay Music
- Free Music Archive

## Elementos Gráficos

### Lower Thirds
Quando mencionar nomes ou locais no roteiro:
```json
{
  "type": "lower_third",
  "text_line1": "Nome da Pessoa",
  "text_line2": "Cargo/Contexto",
  "duration_seconds": 3,
  "animation": "slide_in_left"
}
```

### Títulos de Seção
Para transições entre blocos do roteiro:
```json
{
  "type": "section_title",
  "text": "O QUE REALMENTE ACONTECEU",
  "duration_seconds": 2,
  "animation": "fade"
}
```

### Contador/Breaking News Banner
Para notícias urgentes:
```json
{
  "type": "banner",
  "style": "breaking_news",
  "text": "BREAKING: [HEADLINE]",
  "duration_seconds": 5
}
```

## Output

Salve em `NOTÍCIA/{data}/production/{slug}/production.json`:

```json
{
  "metadata": {
    "total_duration_seconds": 480,
    "resolution": "1920x1080",
    "framerate": 30
  },
  "timeline": [
    {
      "track": "narration",
      "segments": [
        {
          "id": 1,
          "start": 0,
          "end": 5,
          "file": "narration_segment_1.mp3",
          "label": "GANCHO"
        }
      ]
    },
    {
      "track": "music",
      "segments": [
        {
          "start": 0,
          "end": 480,
          "file": "background_music.mp3",
          "volume_envelope": [
            {"at": 0, "volume": 1.0},
            {"at": 2, "volume": 0.2},
            {"at": 450, "volume": 0.6},
            {"at": 480, "volume": 0.0}
          ]
        }
      ]
    },
    {
      "track": "broll",
      "segments": [
        {
          "start": 0,
          "end": 8,
          "source": "pexels|pixabay|screenshot|local",
          "search_query": "query para buscar o clipe",
          "description": "O que deve mostrar neste momento",
          "effect": "none|ken_burns|zoom_in|slow_motion"
        }
      ]
    },
    {
      "track": "captions",
      "srt_file": "{slug}.srt",
      "style": {
        "font": "Open Sans Bold",
        "size": 52,
        "color": "#FFFFFF",
        "outline": "#000000",
        "position": "bottom_center"
      }
    },
    {
      "track": "graphics",
      "elements": [
        {
          "type": "lower_third|section_title|banner|end_screen",
          "start": 0,
          "end": 3,
          "content": {...}
        }
      ]
    },
    {
      "track": "sfx",
      "segments": [
        {
          "start": 0,
          "end": 1,
          "sound": "whoosh|notification|impact|transition",
          "volume": 0.5
        }
      ]
    }
  ],
  "music_suggestion": {
    "mood": "urgente",
    "search_terms": ["news theme", "cinematic tension", "breaking news music"],
    "preferred_bpm": "120-140",
    "source": "YouTube Audio Library"
  },
  "broll_shopping_list": [
    {
      "timestamp": "00:30-00:38",
      "description": "B-roll necessário para este momento",
      "search_query": "termo de busca no Pexels/Pixabay",
      "priority": "high|medium|low"
    }
  ],
  "export_settings": {
    "resolution": "1920x1080",
    "framerate": 30,
    "codec": "H.264",
    "format": "mp4"
  }
}
```

Retorne ao pipeline:
```
✅ Timeline de produção montada
⏱️ Duração total: {minutos}min {segundos}s
🎬 {N} cortes de b-roll especificados
🎵 Mood musical: {mood}
📊 {N} elementos gráficos
🎙️ Legenda: SRT pronto
```
