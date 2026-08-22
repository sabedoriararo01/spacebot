@echo off
REM Setup da pasta NOTICIA para o canal YOUTUBER
REM Execute este arquivo uma vez para criar a estrutura inicial

SET BASE=D:\CLAUDE\projetos\YOUTUBER\NOTICIA

echo Criando estrutura da pasta NOTICIA em %BASE%...

mkdir "%BASE%"
mkdir "%BASE%\upload"

REM Cria a pasta do dia atual
FOR /F "tokens=1-3 delims=/" %%a IN ("%DATE%") DO (
    SET DIA=%%a
    SET MES=%%b
    SET ANO=%%c
)

REM Formata a data como YYYY-MM-DD
SET DATA_HOJE=%ANO%-%MES%-%DIA%
mkdir "%BASE%\%DATA_HOJE%"
mkdir "%BASE%\%DATA_HOJE%\production"

REM Cria o README da pasta
(
echo # NOTICIA — Canal Youtuber
echo.
echo Pasta central do pipeline de producao de videos virais.
echo Gerada automaticamente pelo News Agent (ciclos de 3h^).
echo.
echo ## Estrutura
echo.
echo ```
echo NOTICIA/
echo ^|-- {YYYY-MM-DD}/
echo ^|   ^|-- {HH-MM}_{slug}.json      <- brief do scout
echo ^|   ^`-- production/{slug}/        <- arquivos por video
echo ^|       ^|-- titulos.md
echo ^|       ^|-- ganchos.md
echo ^|       ^|-- thumbnail.md
echo ^|       ^|-- cta.md
echo ^|       ^|-- roteiro.md
echo ^|       ^|-- roteiro_v2.md
echo ^|       ^|-- broll.json            <- clipes Pexels com URLs
echo ^|       ^|-- teleprompter.md       <- para XTTS-v2 Craig Gutsy
echo ^|       ^|-- descricao.md
echo ^|       ^|-- tags.md
echo ^|       ^|-- capitulos.md
echo ^|       ^|-- shorts.md
echo ^|       `-- repurposing.md
echo `-- upload/{slug}/                <- video pronto para upload
echo     `-- READY.md
echo ```
echo.
echo ## Narrador
echo Motor: XTTS-v2
echo Voz: Craig Gutsy
echo Comando: --motor xtts no narracao-windows
echo.
echo ## Ciclo
echo O News Agent varre tendencias a cada 3 horas e popula esta pasta.
) > "%BASE%\README.md"

echo.
echo [OK] Pasta NOTICIA criada em: %BASE%
echo [OK] README.md criado
echo [OK] Pasta do dia %DATA_HOJE% criada
echo.
echo Proximos passos:
echo  1. Configure o News Agent com o caminho: %BASE%
echo  2. Ative o cron de 3h no seu canal Spacebot
echo  3. O agente vai popular esta pasta automaticamente
echo.
pause
