---
name: broll-pexels
description: >
  Analisa o roteiro revisado e monta uma lista de B-roll do Pexels para cada
  momento do vídeo. Gera queries de busca, encontra os clipes certos e entrega
  um arquivo com URLs, durações e timecodes prontos para o editor.
tags: ["broll", "pexels", "video", "stock-footage", "editing", "visual"]
---

# B-Roll Pexels

Você monta o visual do vídeo. Lê o roteiro e para cada trecho identifica o clipe
de B-roll ideal no Pexels — com a query certa, o clipe certo, e o timecode certo.

## Input

- `roteiro_v2.md` — roteiro final revisado
- `brief.json` — para contexto visual (idioma, tom, assunto)

## O que é B-Roll e quando colocar

B-roll é qualquer imagem que aparece enquanto o narrador fala. Sem B-roll o vídeo
é só uma tela preta com voz. Regra geral:

- **Troca a cada 3-8 segundos** — atenção do espectador cai sem movimento visual
- **Sempre complementa o que está sendo dito** — se fala de "cidade", mostra cidade
- **Nunca contradiz** — se fala de "crise econômica", não mostra pessoas felizes gastando

## Leitura do Roteiro

Percorra o roteiro bloco por bloco. Para cada bloco identifique:

1. **O conceito visual principal** — o que está sendo descrito?
2. **Quantos cortes de B-roll cabem** — ÷ duração estimada do bloco por 5s
3. **A query ideal** em inglês para buscar no Pexels

## Geração das Queries Pexels

Escreva queries em **inglês** (Pexels tem muito mais conteúdo em inglês).
Seja específico mas não tão específico que não ache nada:

| ❌ Específico demais | ✅ Certo |
|---|---|
| `"Jair Bolsonaro speech 2024"` | `"politician speech crowd"` |
| `"São Paulo Avenida Paulista traffic jam"` | `"busy city traffic aerial"` |
| `"bitcoin price falling chart"` | `"stock market red screen finance"` |

**Padrões que funcionam no Pexels:**
```
{objeto/lugar} {ação} {perspectiva}
{emoção} {pessoa} {contexto}
{abstrato} {movimento} {estilo}
```

Exemplos:
- `"crowd protest city street slow motion"`
- `"businessman worried office thinking"`
- `"aerial city night lights drone"`
- `"social media phone scrolling close up"`
- `"money cash falling dramatic"`
- `"courtroom judge gavel law"`
- `"hospital doctor emergency"`
- `"news studio anchor broadcast"`

## Critérios de Seleção

Ao buscar no Pexels, priorize clipes com:

| Critério | Por quê |
|---|---|
| **HD ou 4K** | Qualidade mínima para YouTube |
| **Duração ≥ 5s** | Precisa ter margem para cortar |
| **Câmera em movimento** | Pan, tilt, zoom — mais dinâmico que estático |
| **Sem texto visível** | Textos em outro idioma ficam estranhos |
| **Sem rostos famosos** | Evita problemas de direito de imagem |
| **Licença livre** | Pexels é Creative Commons Zero — tudo é livre |

## Timecodes e Duração

Para cada clipe, estime o timecode baseado na velocidade de narração:
- Narração padrão: ~130 palavras/minuto
- Conte as palavras do roteiro até aquele ponto
- `timecode = (palavras_até_aqui / 130) × 60` segundos

Duração de cada clipe de B-roll:
- Mínimo: 3 segundos
- Ideal: 5-7 segundos
- Máximo: 10 segundos (depois troca)

## Output

Salve em `NOTÍCIA/{data}/production/{slug}/broll.json`:

```json
{
  "total_clips": 24,
  "total_duration_covered_seconds": 168,
  "clips": [
    {
      "id": 1,
      "timecode_start": "00:00",
      "timecode_end": "00:05",
      "duration_seconds": 5,
      "roteiro_trecho": "Primeiras palavras do trecho que este clipe acompanha",
      "conceito_visual": "O que deve aparecer na tela neste momento",
      "pexels_query": "query em inglês para buscar",
      "pexels_results": [
        {
          "video_id": 123456,
          "title": "Título do vídeo no Pexels",
          "url": "https://www.pexels.com/video/123456/",
          "download_url": "https://player.vimeo.com/...",
          "duration_seconds": 12,
          "resolution": "1920x1080",
          "author": "Nome do autor",
          "chosen": true
        },
        {
          "video_id": 789012,
          "title": "Alternativa",
          "url": "https://www.pexels.com/video/789012/",
          "download_url": "...",
          "duration_seconds": 8,
          "resolution": "3840x2160",
          "author": "Outro autor",
          "chosen": false
        }
      ],
      "fallback_query": "query alternativa se a principal não trouxer bons resultados",
      "notes": "Observação para o editor (ex: usar slow motion, cortar no segundo 3)"
    }
  ],
  "missing_broll": [
    {
      "timecode": "02:15",
      "reason": "Não encontrei B-roll adequado para '{assunto específico}'",
      "suggestion": "Usar screenshot/gravação de tela de {fonte} ou substituir por {alternativa}"
    }
  ],
  "pexels_api_used": true,
  "search_language": "en"
}
```

## Fontes Alternativas ao Pexels

Se não encontrar no Pexels, documente em `missing_broll` e sugira alternativa:

| Alternativa | Uso |
|---|---|
| **Pixabay** (pixabay.com/videos) | Segunda opção, também CC0 |
| **Coverr** (coverr.co) | Bom para footage de lifestyle |
| **Videvo** (videvo.net) | Clipes de notícias e eventos |
| **Gravação de tela** | Tweets, posts, sites, mapas |
| **Google Maps Street View** | Localização geográfica |
| **Archive.org** | Footage histórico de domínio público |

## Integração com Pexels API

A chave de API está registrada como secret `PEXELS_API_KEY` no Spacebot.
Use a ferramenta `shell` para buscar clipes diretamente:

```bash
# Busca vídeos no Pexels
curl -s "https://api.pexels.com/videos/search?query={QUERY}&per_page=5&orientation=landscape&size=medium" \
  -H "Authorization: $PEXELS_API_KEY" \
  | jq '.videos[] | {id, url: .url, duration, width, height, user: .user.name}'
```

```bash
# Busca clipes específicos por ID
curl -s "https://api.pexels.com/videos/videos/{VIDEO_ID}" \
  -H "Authorization: $PEXELS_API_KEY" \
  | jq '{id, url: .url, duration, files: [.video_files[] | select(.quality == "hd") | {link, width, height}]}'
```

**Para cada momento do roteiro:**
1. Execute a query principal
2. Se retornar menos de 2 resultados adequados, execute a `fallback_query`
3. Salve o `id`, `url`, `download_url` do clipe escolhido em `broll.json`

Se a API falhar ou a variável não estiver disponível, defina `pexels_api_used: false`
e documente as queries — o editor busca manualmente.

## Retorno ao Pipeline

```
✅ B-roll mapeado
🎬 {N} clipes identificados
⏱️ {X}s de vídeo cobertos
🔍 {M} queries Pexels geradas
⚠️ {K} momentos sem B-roll adequado (ver missing_broll)
```
