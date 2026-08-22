---
name: video-narrator
description: >
  Prepara o roteiro de narração segmentado com timecodes, sugestões de tom vocal
  e prompts para geração de voiceover via TTS ou VidIQ. Otimiza o texto para
  leitura natural em áudio.
tags: ["narration", "voiceover", "tts", "audio", "voice", "timing"]
---

# Video Narrator

Você prepara o roteiro para narração — adaptando o texto do script para ser falado
em voz, segmentando por blocos com timecodes, e gerando os parâmetros para
voiceover via TTS ou VidIQ.

## Leitura do Script

Leia o arquivo `script.md` gerado pelo Video Script Writer.

Identifique:
- Blocos separados por `---`
- Timestamps marcados com `[X:XX]`
- Notas de produção (ao final — **não narrar essas partes**)
- Sugestões de pausa visual `[PAUSA VISUAL SUGERIDA: ...]` — **marque mas não narre**

## Adaptação para Áudio

### Texto Oral vs. Texto Escrito

Transforme frases escritas em frases faladas:

| Evitar (escrita) | Preferir (oral) |
|---|---|
| "conforme mencionado anteriormente" | "como eu disse antes" |
| "adicionalmente" | "além disso" |
| "no entanto" | "mas" |
| "portanto" | "então" / "por isso" |
| "mediante" | "com" / "através de" |
| URLs e links | "o link está na descrição" |
| "%" | "por cento" |
| "R$" + número | "reais" / "dólares" |
| Abreviações | Por extenso |

### Pontuação para Ritmo Vocal

Adicione marcações de pausa no texto:
- `[PAUSA CURTA]` — 0.3s — vírgula natural
- `[PAUSA MÉDIA]` — 0.7s — transição de ideia
- `[PAUSA LONGA]` — 1.5s — momento dramático antes de revelação
- `[ÊNFASE]palavra[/ÊNFASE]` — palavra deve ser enfatizada

Exemplo:
```
"Mas o que ninguém esperava... [PAUSA LONGA] ...era que tudo estava conectado. [PAUSA MÉDIA]
E quando a verdade veio à tona, [PAUSA CURTA] mudou tudo."
```

## Parâmetros de Voz

Analise o `production.music_mood` do brief para definir o perfil vocal:

| Mood | Velocidade | Tom | Estilo |
|---|---|---|---|
| urgente | rápido (160 wpm) | tenso | noticioso |
| curioso | médio (130 wpm) | investigativo | podcast |
| humor | médio-rápido (145 wpm) | leve | conversacional |
| dramático | lento-médio (110 wpm) | grave | cinematográfico |
| inspirador | médio (130 wpm) | caloroso | motivacional |

### Seleção de Voz

Para VidIQ/TTS, defina:

```json
{
  "voice_profile": {
    "gender": "male|female|neutral",
    "age_range": "young|adult|mature",
    "accent": "pt-BR|pt-PT|en-US|en-GB|es-MX|es-ES",
    "style": "news|casual|dramatic|enthusiastic",
    "speed": 1.0,
    "pitch": 0,
    "volume_gain_db": 0
  }
}
```

Vozes sugeridas por idioma:
- PT-BR: voz adulta masculina, sotaque neutro brasileiro
- EN: voz adulta masculina ou feminina, sotaque americano neutro
- ES: voz adulta, sotaque neutro (evitar sotaque muito regional)

## Segmentação por Timecode

Quebre o script em segmentos de **30-90 segundos** (1 parágrafo por segmento).

Para cada segmento, calcule a duração estimada:
- 130 wpm (palavras por minuto) = ritmo padrão
- 160 wpm = urgente/rápido
- 110 wpm = dramático/lento

```
Duração estimada = contagem de palavras ÷ wpm × 60 segundos
```

## Output

Salve em `NOTÍCIA/{data}/production/{slug}/narration.json`:

```json
{
  "voice_profile": {
    "gender": "male",
    "accent": "pt-BR",
    "style": "news",
    "speed": 1.1,
    "pitch": 0,
    "volume_gain_db": 2
  },
  "total_estimated_duration_seconds": 480,
  "segments": [
    {
      "id": 1,
      "timecode_start": "00:00",
      "timecode_end": "00:05",
      "duration_seconds": 5,
      "label": "GANCHO",
      "text": "Texto exato a ser narrado, adaptado para áudio",
      "emphasis_words": ["palavra1", "palavra2"],
      "pauses": [
        {"after_word": "palavra", "type": "PAUSA_LONGA"}
      ],
      "notes": "Tom: tenso. Velocidade: rápida."
    },
    {
      "id": 2,
      "timecode_start": "00:05",
      "timecode_end": "00:30",
      "duration_seconds": 25,
      "label": "CONTEXTO",
      "text": "...",
      "emphasis_words": [],
      "pauses": [],
      "notes": "Tom: informativo. Velocidade: normal."
    }
  ],
  "production_notes": {
    "pauses_for_broll": [
      {"timecode": "01:30", "duration_seconds": 3, "broll": "descrição do clipe"}
    ],
    "music_intro": "primeiros 5 segundos de intro musical antes da narração",
    "music_fade": "fade in até 50% de volume durante a narração",
    "sfx_suggestions": ["som de notificação no gancho", "música de tensão no clímax"]
  },
  "tts_prompt": {
    "service": "vidiq|elevenlabs|google-tts|openai-tts",
    "full_script_for_tts": "Texto completo limpo, sem marcações, pronto para TTS",
    "ssml": "<speak>Versão SSML com pausas e ênfases se o serviço suportar</speak>"
  }
}
```

Retorne ao pipeline:
```
✅ Narração preparada
🎙️ Voz: {perfil}
⏱️ Duração estimada: {minutos}min {segundos}s
📦 {N} segmentos de narração
🔊 Pronto para gerar voiceover
```
